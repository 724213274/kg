<template>
  <el-dialog
    v-model="visible"
    :title="title"
    width="720px"
    destroy-on-close
    :close-on-click-modal="false"
  >
    <el-form :model="form" label-width="90px">
      <el-form-item label="版本号" required>
        <el-input v-model="form.versionName" maxlength="32" placeholder="例如：8.1.2" />
        <div class="mt-1 text-xs text-[#909399]">App 会按版本号比较更新，例如 8.1.2 大于 8.1.1。</div>
      </el-form-item>

      <el-form-item label="APK 上传">
        <div class="w-full">
          <el-upload
            :http-request="uploadApk"
            :before-upload="beforeUpload"
            :show-file-list="false"
            accept=".apk,application/vnd.android.package-archive"
          >
            <el-button :loading="uploading">
              {{ uploading ? `上传中 ${uploadPercent}%` : "选择 APK 并上传" }}
            </el-button>
          </el-upload>
          <el-progress
            v-if="uploading"
            :percentage="uploadPercent"
            :stroke-width="8"
            class="mt-2"
          />
          <div v-if="form.fileName" class="mt-2 text-xs text-[#606266]">
            已上传：{{ form.fileName }}
            <span v-if="form.fileSize">（{{ formatSize(form.fileSize) }}）</span>
          </div>
          <div class="mt-1 text-xs text-[#909399]">
            上传到腾讯云 COS 独立目录 app/versions，仅支持 .apk，单文件不超过 300MB。
          </div>
        </div>
      </el-form-item>

      <el-form-item label="下载地址" required>
        <el-input
          v-model="form.downloadUrl"
          maxlength="500"
          placeholder="上传 APK 后自动填入，也可以手动修改为其他 HTTPS 下载地址"
        />
      </el-form-item>

      <el-form-item label="更新说明">
        <el-input
          v-model="form.releaseNotes"
          type="textarea"
          :rows="4"
          maxlength="4000"
          show-word-limit
          placeholder="例如：修复笔记自动保存问题、优化视频播放体验"
        />
      </el-form-item>

      <el-form-item label="强制更新">
        <div class="flex items-center gap-3">
          <el-switch v-model="forceUpdate" />
          <span class="text-xs text-[#909399]">开启后 App 启动检测到该版本时不能跳过更新</span>
        </div>
      </el-form-item>

      <el-form-item label="发布状态">
        <el-radio-group v-model="form.status">
          <el-radio :value="0">草稿</el-radio>
          <el-radio :value="1">已发布</el-radio>
        </el-radio-group>
        <div class="mt-1 w-full text-xs text-[#909399]">保存为已发布时，其他已发布版本会自动变为草稿。</div>
      </el-form-item>
    </el-form>

    <template #footer>
      <el-button @click="visible = false">取消</el-button>
      <el-button type="primary" :loading="saving" :disabled="uploading" @click="save">保存</el-button>
    </template>
  </el-dialog>
</template>

<script lang="ts" setup>
import { reactive, ref } from "vue";
import { ElMessage, type UploadRequestOptions } from "element-plus";
import axios from "axios";
import baseService from "@/service/baseService";
import app from "@/constants/app";
import { getToken } from "@/utils/cache";

const emit = defineEmits<{
  (e: "refreshDataList"): void;
}>();

const visible = ref(false);
const title = ref("新增版本");
const saving = ref(false);
const uploading = ref(false);
const uploadPercent = ref(0);
const forceUpdate = ref(false);
const form = reactive<{
  id?: string;
  versionName: string;
  downloadUrl: string;
  fileName: string;
  fileSize?: number;
  releaseNotes: string;
  status: number;
}>({
  id: undefined,
  versionName: "",
  downloadUrl: "",
  fileName: "",
  fileSize: undefined,
  releaseNotes: "",
  status: 0
});

const resetForm = () => {
  form.id = undefined;
  form.versionName = "";
  form.downloadUrl = "";
  form.fileName = "";
  form.fileSize = undefined;
  form.releaseNotes = "";
  form.status = 0;
  forceUpdate.value = false;
  uploadPercent.value = 0;
};

const init = (id?: string) => {
  resetForm();
  if (id) {
    baseService.get(`/app/version/${id}`).then((res) => {
      const data = res.data || {};
      form.id = data.id;
      form.versionName = data.versionName || "";
      form.downloadUrl = data.downloadUrl || "";
      form.fileName = data.fileName || "";
      form.fileSize = data.fileSize == null ? undefined : Number(data.fileSize);
      form.releaseNotes = data.releaseNotes || "";
      form.status = Number(data.status || 0);
      forceUpdate.value = Number(data.forceUpdate || 0) === 1;
      title.value = "编辑版本";
      visible.value = true;
    });
    return;
  }
  title.value = "新增版本";
  visible.value = true;
};

const beforeUpload = (file: File) => {
  if (!file.name.toLowerCase().endsWith(".apk")) {
    ElMessage.error("仅支持 .apk 安装包");
    return false;
  }
  if (file.size > 300 * 1024 * 1024) {
    ElMessage.error("APK 文件不能超过 300MB");
    return false;
  }
  return true;
};

const uploadApk = async (options: UploadRequestOptions) => {
  const file = options.file as File;
  const formData = new FormData();
  formData.append("file", file);
  uploading.value = true;
  uploadPercent.value = 0;
  try {
    const res = await axios.post(`${app.api}/app/version/upload`, formData, {
      headers: { token: getToken() },
      onUploadProgress: (event) => {
        if (event.total) {
          uploadPercent.value = Math.min(99, Math.round((event.loaded / event.total) * 100));
        }
      }
    });
    if (res.data.code !== 0) {
      ElMessage.error(res.data.msg || "APK 上传失败");
      options.onError(new Error(res.data.msg || "APK 上传失败") as any);
      return;
    }
    const data = res.data.data || {};
    uploadPercent.value = 100;
    form.downloadUrl = data.url || "";
    form.fileName = data.fileName || file.name;
    form.fileSize = Number(data.fileSize || file.size);
    options.onSuccess(res.data);
    ElMessage.success("APK 上传成功，下载地址已自动填入");
  } catch (error) {
    ElMessage.error("APK 上传失败");
    options.onError(error as any);
  } finally {
    uploading.value = false;
  }
};

const save = () => {
  if (!form.versionName.trim()) {
    ElMessage.warning("请输入版本号");
    return;
  }
  if (!form.downloadUrl.trim()) {
    ElMessage.warning("请上传 APK 或填写下载地址");
    return;
  }
  saving.value = true;
  const payload = {
    id: form.id,
    versionName: form.versionName.trim(),
    downloadUrl: form.downloadUrl.trim(),
    fileName: form.fileName.trim(),
    fileSize: form.fileSize,
    releaseNotes: form.releaseNotes.trim(),
    forceUpdate: forceUpdate.value ? 1 : 0,
    status: Number(form.status || 0)
  };
  const request = form.id ? baseService.put("/app/version", payload) : baseService.post("/app/version", payload);
  request
    .then(() => {
      ElMessage.success(form.status === 1 ? "版本已保存并发布" : "版本已保存为草稿");
      visible.value = false;
      emit("refreshDataList");
    })
    .finally(() => {
      saving.value = false;
    });
};

const formatSize = (value?: number) => {
  const size = Number(value || 0);
  if (!size) return "-";
  if (size >= 1024 * 1024) return `${(size / 1024 / 1024).toFixed(1)} MB`;
  if (size >= 1024) return `${(size / 1024).toFixed(1)} KB`;
  return `${size} B`;
};

defineExpose({ init });
</script>
