<template>
  <el-dialog
    v-model="visible"
    :title="title"
    width="900px"
    destroy-on-close
    :close-on-click-modal="false"
    :before-close="handleBeforeClose"
  >
    <el-form :model="form" label-width="76px">
      <div class="grid grid-cols-1 gap-4 md:grid-cols-2">
        <el-form-item label="标题" required>
          <el-input v-model="form.title" maxlength="80" placeholder="请输入内容标题" />
        </el-form-item>
        <el-form-item label="科目">
          <el-select v-model="form.subject" class="w-full">
            <el-option label="行测" value="行测" />
            <el-option label="申论" value="申论" />
          </el-select>
        </el-form-item>
      </div>

      <el-form-item label="素材">
        <div class="w-full">
          <el-upload
            :http-request="uploadMedia"
            :before-upload="beforeUpload"
            :show-file-list="false"
            accept="image/*,video/*"
            multiple
          >
            <el-button>+ 上传图片/视频</el-button>
          </el-upload>
          <div v-if="form.media.length" class="mt-3 flex flex-wrap gap-3">
            <div
              v-for="(item, index) in form.media"
              :key="item.url"
              class="relative h-16 w-24 overflow-hidden rounded-lg bg-slate-900"
            >
              <img v-if="item.type === 'image'" :src="item.url" class="h-full w-full object-cover" />
              <video
                v-else
                :src="item.url"
                :poster="item.poster || undefined"
                class="h-full w-full object-cover"
                muted
              ></video>
              <button
                type="button"
                class="absolute right-1 top-1 flex h-5 w-5 items-center justify-center rounded-full bg-black/60 text-xs text-white"
                @click="removeMedia(index)"
              >
                ×
              </button>
              <button
                type="button"
                class="absolute inset-x-0 bottom-0 bg-black/55 py-0.5 text-xs text-white"
                @click="insertMedia(item)"
              >
                插入编辑器
              </button>
              <span
                v-if="item.type === 'video' && item.duration"
                class="pointer-events-none absolute left-1 top-1 rounded bg-black/60 px-1 text-[10px] text-white"
              >
                {{ formatDuration(item.duration) }}
              </span>
            </div>
          </div>
          <div v-else class="mt-2 text-xs text-[#909399]">
            支持 JPG、PNG、GIF、WebP、MP4、WebM，单文件不超过 100MB；视频上传后自动生成封面与时长。
          </div>
        </div>
      </el-form-item>

      <el-form-item label="内容">
        <WangEditor
          ref="editorRef"
          v-model="form.content"
          :style="'height: 280px;'"
          placeholder="在这里编写笔记内容，可插入已上传的图片或视频……"
        />
      </el-form-item>
    </el-form>

    <template #footer>
      <div class="flex flex-wrap items-center justify-between gap-3">
        <span
          class="text-xs"
          :class="autosaveState === 'failed' ? 'text-red-500' : 'text-[#909399]'"
        >
          {{ autosaveHint }}
        </span>
        <div class="flex items-center gap-2">
          <el-button @click="closeDialog">取消</el-button>
          <el-button
            class="!border-amber-300 !bg-amber-50 !text-amber-700 hover:!bg-amber-100"
            @click="saveForm('草稿')"
          >
            草稿
          </el-button>
          <el-button type="primary" :loading="submitting" @click="saveForm('已发布')">保存</el-button>
        </div>
      </div>
    </template>
  </el-dialog>
</template>

<script lang="ts" setup>
import { computed, nextTick, onBeforeUnmount, reactive, ref, watch } from "vue";
import { ElMessage, type UploadRequestOptions } from "element-plus";
import axios from "axios";
import baseService from "@/service/baseService";
import WangEditor from "@/components/wang-editor/index.vue";
import app from "@/constants/app";
import { getToken } from "@/utils/cache";

interface NoteMedia {
  type: string;
  name: string;
  url: string;
  size?: number;
  poster?: string;
  duration?: number;
}

const emit = defineEmits<{
  (e: "refreshDataList"): void;
}>();

const visible = ref(false);
const title = ref("新增笔记");
const editorRef = ref<{ insertHTML: (html: string) => void }>();
const submitting = ref(false);
const uploadCount = ref(0);
const autosaveState = ref<"idle" | "saving" | "saved" | "failed">("idle");
const form = reactive<{
  id?: string;
  title: string;
  subject: string;
  content: string;
  media: NoteMedia[];
}>({
  id: undefined,
  title: "",
  subject: "行测",
  content: "",
  media: []
});

let hydrating = false;
let dirty = false;
let autosaving = false;
let autosaveTimer: ReturnType<typeof setTimeout> | null = null;

const autosaveHint = computed(() => {
  if (autosaveState.value === "saving") return "自动保存中…";
  if (autosaveState.value === "failed") return "自动保存失败，请稍后重试或手动保存";
  if (autosaveState.value === "saved") return "草稿已自动保存";
  if (form.id) return "草稿已自动保存";
  return "填写内容后将自动保存草稿";
});

const formatDuration = (value?: number) => {
  if (!value || value <= 0) return "";
  const total = Math.round(value);
  return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, "0")}`;
};

const clearAutosaveTimer = () => {
  if (autosaveTimer) {
    clearTimeout(autosaveTimer);
    autosaveTimer = null;
  }
};

const hasContent = () =>
  Boolean(form.title.trim() || form.content.trim() || form.media.length);

const buildPayload = (status: string) => ({
  id: form.id,
  title: form.title.trim() || "未命名学习笔记",
  subject: form.subject,
  status,
  content: form.content,
  media: form.media
});

const scheduleAutosave = () => {
  if (!visible.value || hydrating) return;
  dirty = true;
  autosaveState.value = "idle";
  clearAutosaveTimer();
  autosaveTimer = setTimeout(() => {
    autosaveDraft();
  }, 1500);
};

const autosaveDraft = async () => {
  if (!visible.value || hydrating || submitting.value || autosaving) return;
  if (uploadCount.value > 0) {
    scheduleAutosave();
    return;
  }
  if (!dirty || !hasContent()) return;
  autosaving = true;
  autosaveState.value = "saving";
  try {
    const payload = buildPayload("草稿");
    const res = form.id
      ? await baseService.put("/note", payload)
      : await baseService.post("/note", payload);
    if (!form.id && res.data?.id) {
      form.id = String(res.data.id);
    }
    dirty = false;
    autosaveState.value = "saved";
  } catch {
    autosaveState.value = "failed";
  } finally {
    autosaving = false;
  }
};

const flushAutosave = async () => {
  clearAutosaveTimer();
  if (dirty && hasContent()) {
    await autosaveDraft();
  }
};

const closeDialog = async () => {
  if (submitting.value) return;
  await flushAutosave();
  hydrating = true;
  visible.value = false;
};

const handleBeforeClose = async (done: () => void) => {
  if (submitting.value) return;
  await flushAutosave();
  hydrating = true;
  done();
};

watch(
  () => [form.title, form.subject, form.content, JSON.stringify(form.media)],
  () => {
    if (!visible.value || hydrating) return;
    scheduleAutosave();
  }
);

const resetForm = () => {
  form.id = undefined;
  form.title = "";
  form.subject = "行测";
  form.content = "";
  form.media = [];
  autosaveState.value = "idle";
  dirty = false;
};

const init = (id?: string) => {
  clearAutosaveTimer();
  hydrating = true;
  dirty = false;
  autosaveState.value = "idle";
  if (id) {
    baseService.get(`/note/${id}`).then(async (res) => {
      const data = res.data;
      form.id = data.id;
      form.title = data.title || "";
      form.subject = data.subject || "行测";
      form.content = data.content || "";
      form.media = data.media || [];
      title.value = "编辑内容";
      visible.value = true;
      await nextTick();
      hydrating = false;
    });
    return;
  }

  resetForm();
  title.value = "新增内容";
  visible.value = true;
  nextTick(() => {
    hydrating = false;
  });
};

const beforeUpload = (file: File) => {
  const isMedia = file.type.startsWith("image/") || file.type.startsWith("video/");
  if (!isMedia) {
    ElMessage.error("仅支持图片或视频文件");
    return false;
  }
  if (file.size > 100 * 1024 * 1024) {
    ElMessage.error("单个文件不能超过 100MB");
    return false;
  }
  return true;
};

const uploadMedia = async (options: UploadRequestOptions) => {
  const file = options.file as File;
  const formData = new FormData();
  formData.append("file", file);
  uploadCount.value += 1;

  try {
    const res = await axios.post(`${app.api}/sys/oss/upload`, formData, {
      headers: { token: getToken() }
    });
    if (res.data.code !== 0) {
      ElMessage.error(res.data.msg || "上传失败");
      options.onError(new Error(res.data.msg || "上传失败") as any);
      return;
    }
    const payload = res.data.data || {};
    form.media.push({
      type: file.type.startsWith("video/") ? "video" : "image",
      name: payload.name || file.name,
      url: payload.src,
      size: payload.size || file.size,
      poster: payload.poster || "",
      duration: typeof payload.duration === "number" ? payload.duration : undefined
    });
    options.onSuccess(res.data);
    ElMessage.success("上传成功");
  } catch (error) {
    ElMessage.error("上传失败");
    options.onError(error as any);
  } finally {
    uploadCount.value = Math.max(0, uploadCount.value - 1);
  }
};

const removeMedia = (index: number) => {
  form.media.splice(index, 1);
};

const insertMedia = (item: NoteMedia) => {
  const html =
    item.type === "image"
      ? `<img src="${item.url}" alt="" />`
      : `<video src="${item.url}" controls></video>`;
  editorRef.value?.insertHTML(html);
  ElMessage.success("已插入编辑器");
};

const saveForm = async (status: string) => {
  if (!form.title.trim()) {
    ElMessage.warning("请输入内容标题");
    return;
  }
  clearAutosaveTimer();
  submitting.value = true;
  try {
    const payload = buildPayload(status);
    const res = form.id
      ? await baseService.put("/note", payload)
      : await baseService.post("/note", payload);
    if (!form.id && res.data?.id) {
      form.id = String(res.data.id);
    }
    ElMessage.success(status === "草稿" ? "草稿已保存" : "内容已发布");
    dirty = false;
    hydrating = true;
    visible.value = false;
    emit("refreshDataList");
  } finally {
    submitting.value = false;
  }
};

onBeforeUnmount(clearAutosaveTimer);

defineExpose({ init });
</script>
