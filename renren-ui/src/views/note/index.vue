<template>
  <div class="mod-note">
    <div class="mb-4 flex items-start justify-between gap-4">
      <div>
        <div class="text-xl font-semibold text-[#303133]">笔记内容管理</div>
        <div class="mt-1 text-sm text-[#909399]">
          管理笔记内容与图片/视频素材，支持新增、查看、编辑、发布、删除、收藏与搜索热词运营。
        </div>
      </div>
      <el-button type="primary" @click="openCreate">新增笔记</el-button>
    </div>

    <div class="mb-4 grid grid-cols-1 gap-4 md:grid-cols-4">
      <div class="flex items-center justify-between rounded-lg bg-white px-5 py-4 shadow-sm">
        <div>
          <div class="text-2xl font-semibold">{{ overview.total }}</div>
          <div class="mt-1 text-sm text-[#909399]">内容总数</div>
        </div>
        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-[#e6f8f6] text-xl text-[#13b5a3]">▤</div>
      </div>
      <div class="flex items-center justify-between rounded-lg bg-white px-5 py-4 shadow-sm">
        <div>
          <div class="text-2xl font-semibold">{{ overview.published }}</div>
          <div class="mt-1 text-sm text-[#909399]">已发布</div>
        </div>
        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-[#e8f8ee] text-xl text-[#22a45d]">✓</div>
      </div>
      <div class="flex items-center justify-between rounded-lg bg-white px-5 py-4 shadow-sm">
        <div>
          <div class="text-2xl font-semibold">{{ overview.draft }}</div>
          <div class="mt-1 text-sm text-[#909399]">草稿</div>
        </div>
        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-[#fff5e6] text-xl text-[#d48806]">✎</div>
      </div>
      <div class="flex items-center justify-between rounded-lg bg-white px-5 py-4 shadow-sm">
        <div>
          <div class="text-2xl font-semibold">{{ overview.favorites }}</div>
          <div class="mt-1 text-sm text-[#909399]">收藏记录</div>
        </div>
        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-[#fff1e8] text-xl text-[#e26a3a]">★</div>
      </div>
    </div>

    <div class="mb-4 grid grid-cols-1 gap-4 lg:grid-cols-2">
      <el-card shadow="never" class="!border-0" :body-style="{ padding: '16px 20px' }">
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div>
            <div class="text-sm font-semibold text-[#303133]">搜索热词</div>
            <div class="mt-1 text-xs text-[#909399]">App 搜索面板「热门」读取这里，按排序升序展示</div>
          </div>
          <div class="flex items-center gap-2">
            <el-input
              v-model="newHotKeyword"
              class="!w-[150px]"
              maxlength="32"
              placeholder="新增热词"
              @keyup.enter="addHotKeyword"
            />
            <el-button type="primary" size="small" @click="addHotKeyword">添加</el-button>
          </div>
        </div>
        <div class="mt-3 flex min-h-[32px] flex-wrap items-center gap-2">
          <el-tag
            v-for="item in hotKeywords"
            :key="item.id"
            round
            closable
            @close="deleteHotKeyword(item)"
          >
            {{ item.keyword }}
          </el-tag>
          <span v-if="!hotKeywords.length" class="text-xs text-[#909399]">
            暂无热词，添加后 App 搜索面板将展示
          </span>
        </div>
      </el-card>

      <el-card shadow="never" class="!border-0" :body-style="{ padding: '16px 20px' }">
        <div class="flex items-start justify-between gap-3">
          <div>
            <div class="text-sm font-semibold text-[#303133]">最近搜索记录</div>
            <div class="mt-1 text-xs text-[#909399]">来自 App 的搜索历史，按最近搜索时间排序</div>
          </div>
          <span class="text-xs text-[#909399]">最近 {{ searchHistory.length }} 条</span>
        </div>
        <div class="mt-3 flex max-h-[92px] min-h-[32px] flex-wrap items-start gap-2 overflow-auto">
          <el-tag
            v-for="item in searchHistory"
            :key="item.id || item.keyword"
            type="info"
            effect="plain"
            round
          >
            {{ item.keyword }}
            <span class="ml-1 text-[11px] opacity-70">×{{ item.searchCount || 1 }}</span>
          </el-tag>
          <span v-if="!searchHistory.length" class="text-xs text-[#909399]">暂无搜索记录</span>
        </div>
      </el-card>
    </div>

    <el-card shadow="never" class="!border-0" :body-style="{ padding: '0' }">
      <div class="flex items-center justify-between border-b border-[#ebeef5] px-5 py-4">
        <div class="text-base font-semibold">
          内容列表
          <small class="ml-2 text-xs font-normal text-[#909399]">按科目、状态、收藏筛选</small>
        </div>
      </div>

      <el-form :inline="true" :model="state.dataForm" class="flex flex-wrap items-center gap-3 px-5 py-3">
        <el-form-item class="!mb-0">
          <el-input
            v-model="state.dataForm.keyword"
            class="w-[220px]"
            placeholder="搜索标题、正文或科目"
            clearable
            @keyup.enter="search"
          />
        </el-form-item>
        <el-form-item class="!mb-0">
          <el-select v-model="state.dataForm.subject" class="w-[120px]" placeholder="全部科目" clearable>
            <el-option label="全部科目" value="" />
            <el-option label="行测" value="行测" />
            <el-option label="申论" value="申论" />
          </el-select>
        </el-form-item>
        <el-form-item class="!mb-0">
          <el-select v-model="state.dataForm.status" class="w-[120px]" placeholder="全部状态" clearable>
            <el-option label="全部状态" value="" />
            <el-option label="已发布" value="已发布" />
            <el-option label="草稿" value="草稿" />
          </el-select>
        </el-form-item>
        <el-form-item class="!mb-0">
          <el-select v-model="state.dataForm.favorite" class="w-[120px]" placeholder="收藏状态" clearable>
            <el-option label="全部收藏" value="" />
            <el-option label="已收藏" value="1" />
            <el-option label="未收藏" value="0" />
          </el-select>
        </el-form-item>
        <el-form-item v-if="state.dataForm.favorite === '1'" class="!mb-0">
          <el-select v-model="state.dataForm.favoriteSort" class="w-[120px]" placeholder="收藏排序">
            <el-option label="最近收藏" value="desc" />
            <el-option label="最早收藏" value="asc" />
          </el-select>
        </el-form-item>
        <el-button type="primary" @click="search">查询</el-button>
        <el-button @click="resetSearch">重置</el-button>
      </el-form>

      <div class="px-5 pb-4">
        <el-table v-loading="state.dataListLoading" :data="state.dataList" row-key="id" class="w-full">
          <el-table-column label="标题" min-width="180">
            <template #default="{ row }">
              <div class="truncate font-medium text-[#303133]">{{ row.title }}</div>
            </template>
          </el-table-column>
          <el-table-column label="内容" min-width="240" show-overflow-tooltip>
            <template #default="{ row }">
              <span class="text-[#606266]">{{ contentText(row) }}</span>
            </template>
          </el-table-column>
          <el-table-column label="科目" width="82">
            <template #default="{ row }">
              <el-tag :type="row.subject === '行测' ? 'primary' : 'info'" effect="light" round>{{ row.subject }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="状态" width="92">
            <template #default="{ row }">
              <el-tag :type="row.status === '已发布' ? 'success' : 'warning'" effect="light" round>{{ row.status }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="收藏" width="86" align="center">
            <template #default="{ row }">
              <span
                class="mr-1"
                :class="row.favorited ? 'text-amber-500' : 'text-[#c0c4cc]'"
              >
                {{ row.favorited ? '★' : '☆' }}
              </span>
              <span class="text-[#606266]">{{ row.favoriteCount || 0 }}</span>
            </template>
          </el-table-column>
          <el-table-column label="最近收藏" width="150">
            <template #default="{ row }">
              <span class="text-[#606266]">{{ row.favoriteTime ? formatDateTime(row.favoriteTime) : '-' }}</span>
            </template>
          </el-table-column>
          <el-table-column label="创建人" width="92">
            <template #default="{ row }">
              {{ row.creatorName }}
            </template>
          </el-table-column>
          <el-table-column label="更新时间" width="160">
            <template #default="{ row }">{{ formatDateTime(row.updateDate) }}</template>
          </el-table-column>
          <el-table-column label="操作" width="280" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" @click="openView(row)">查看</el-button>
              <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
              <el-button link type="warning" @click="toggleFavorite(row)">
                {{ row.favorited ? '取消收藏' : '收藏' }}
              </el-button>
              <el-button link type="primary" :disabled="row.status === '已发布'" @click="publishRow(row)">发布</el-button>
              <el-button link type="danger" @click="deleteRow(row)">删除</el-button>
            </template>
          </el-table-column>
          <template #empty>
            <div class="py-10 text-sm text-[#909399]">暂无数据</div>
          </template>
        </el-table>

        <Pagination
          :page="state.page"
          :limit="state.limit"
          :total="state.total"
          @size-change="state.pageSizeChangeHandle"
          @current-change="state.pageCurrentChangeHandle"
        />
      </div>
    </el-card>

    <el-dialog v-model="viewVisible" :title="viewRow.title || '查看内容'" width="760px">
      <div class="mb-4 flex flex-wrap items-center gap-2">
        <el-tag :type="viewRow.subject === '行测' ? 'primary' : 'info'" effect="light" round>
          {{ viewRow.subject }}
        </el-tag>
        <el-tag :type="viewRow.status === '已发布' ? 'success' : 'warning'" effect="light" round>
          {{ viewRow.status }}
        </el-tag>
        <el-tag type="warning" effect="plain" round>
          ★ 收藏 {{ viewRow.favoriteCount || 0 }}
        </el-tag>
        <span v-if="viewRow.favoriteTime" class="text-xs text-[#909399]">
          收藏于：{{ formatDateTime(viewRow.favoriteTime) }}
        </span>
        <span class="text-xs text-[#909399]">更新时间：{{ formatDateTime(viewRow.updateDate) }}</span>
      </div>
      <div class="note-content min-h-[120px] leading-7" v-html="viewRow.content || '<p>暂无内容</p>'"></div>
      <div v-if="viewRow.media?.length" class="mt-4 flex flex-wrap gap-3">
        <template v-for="item in viewRow.media" :key="item.url">
          <div v-if="item.type === 'image'">
            <img :src="item.url" class="max-h-40 rounded-lg" />
          </div>
          <div v-else class="relative">
            <video
              :src="item.url"
              :poster="item.poster || undefined"
              controls
              class="max-h-40 rounded-lg"
            ></video>
            <span
              v-if="item.duration"
              class="pointer-events-none absolute bottom-1 right-1 rounded bg-black/65 px-1.5 py-0.5 text-[10px] text-white"
            >
              {{ formatDuration(item.duration) }}
            </span>
          </div>
        </template>
      </div>
      <template #footer>
        <el-button @click="viewVisible = false">关闭</el-button>
      </template>
    </el-dialog>

    <NoteForm ref="noteFormRef" @refreshDataList="refresh" />
  </div>
</template>

<script lang="ts" setup>
import { onMounted, reactive, ref, toRefs } from "vue";
import { ElMessage, ElMessageBox } from "element-plus";
import useView from "@/hooks/useView";
import baseService from "@/service/baseService";
import Pagination from "@/components/pagination/index.vue";
import NoteForm from "./add-or-update.vue";

interface NoteMedia {
  type: string;
  name: string;
  url: string;
  size?: number;
  poster?: string;
  duration?: number;
}

interface NoteRow {
  id: string;
  title: string;
  subject: string;
  status: string;
  cover?: string;
  summary?: string;
  content?: string;
  media?: NoteMedia[];
  updateDate?: string;
  creatorName?: string;
  favorited?: boolean;
  favoriteCount?: number;
  favoriteTime?: string;
}

interface HotKeyword {
  id: string;
  keyword: string;
  sort?: number;
  enabled?: number;
}

interface SearchHistory {
  id?: string;
  keyword: string;
  searchCount?: number;
  lastSearchDate?: string;
}

const view = reactive({
  getDataListURL: "/note/page",
  getDataListIsPage: true,
  deleteURL: "/note",
  deleteIsBatch: true,
  dataForm: {
    keyword: "",
    subject: "",
    status: "",
    favorite: "",
    favoriteSort: "desc"
  }
});

const state = reactive({ ...useView(view), ...toRefs(view) }) as any;

const overview = reactive({ total: 0, published: 0, draft: 0, favorites: 0 });
const viewVisible = ref(false);
const noteFormRef = ref<{ init: (id?: string) => void }>();
const hotKeywords = ref<HotKeyword[]>([]);
const searchHistory = ref<SearchHistory[]>([]);
const newHotKeyword = ref("");
const viewRow = reactive<NoteRow>({
  id: "",
  title: "",
  subject: "行测",
  status: "草稿",
  content: "",
  media: [],
  favorited: false,
  favoriteCount: 0,
  favoriteTime: ""
});

const loadOverview = () => {
  baseService.get("/note/overview").then((res) => {
    overview.total = Number(res.data.total || 0);
    overview.published = Number(res.data.published || 0);
    overview.draft = Number(res.data.draft || 0);
    overview.favorites = Number(res.data.favorites || 0);
  });
};

const loadHotKeywords = () => {
  baseService.get("/note/hot-keyword/list").then((res) => {
    hotKeywords.value = res.data || [];
  });
};

const loadSearchHistory = () => {
  baseService.get("/note/search/history").then((res) => {
    searchHistory.value = res.data || [];
  });
};

const refresh = () => {
  state.query();
  loadOverview();
  loadHotKeywords();
  loadSearchHistory();
};

const search = () => {
  state.getDataList();
  loadOverview();
};

const resetSearch = () => {
  state.dataForm.keyword = "";
  state.dataForm.subject = "";
  state.dataForm.status = "";
  state.dataForm.favorite = "";
  state.dataForm.favoriteSort = "desc";
  state.getDataList();
};

const addHotKeyword = () => {
  const keyword = newHotKeyword.value.trim();
  if (!keyword) {
    ElMessage.warning("请输入热词");
    return;
  }
  if (hotKeywords.value.some((item) => item.keyword === keyword)) {
    ElMessage.info("该热词已存在");
    return;
  }
  baseService
    .post("/note/hot-keyword", {
      keyword,
      sort: hotKeywords.value.length + 1,
      enabled: 1
    })
    .then(() => {
      ElMessage.success("热词已添加");
      newHotKeyword.value = "";
      loadHotKeywords();
    });
};

const deleteHotKeyword = (item: HotKeyword) => {
  ElMessageBox.confirm(`确定移除热词「${item.keyword}」吗？`, "提示", {
    type: "warning",
    confirmButtonText: "移除",
    cancelButtonText: "取消"
  })
    .then(() => {
      baseService.delete("/note/hot-keyword", [item.id]).then(() => {
        ElMessage.success("热词已移除");
        loadHotKeywords();
      });
    })
    .catch(() => {
      // 取消删除
    });
};

const formatDateTime = (value?: string) => {
  if (!value) return "-";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    return String(value).replace("T", " ").slice(0, 16);
  }
  const pad = (num: number) => String(num).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
};

const formatDuration = (value?: number) => {
  if (!value || value <= 0) return "";
  const total = Math.round(value);
  return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, "0")}`;
};

const contentText = (row: NoteRow) => {
  const div = document.createElement("div");
  div.innerHTML = row.content || "";
  const text = (div.textContent || "").replace(/\s+/g, " ").trim();
  return text || row.summary || "-";
};

const openCreate = () => {
  noteFormRef.value?.init();
};

const openEdit = (row: NoteRow) => {
  noteFormRef.value?.init(row.id);
};

const toggleFavorite = (row: NoteRow) => {
  baseService.post(`/note/${row.id}/favorite`).then((res) => {
    row.favorited = Boolean(res.data?.favorited);
    row.favoriteCount = Number(res.data?.favoriteCount || 0);
    row.favoriteTime = res.data?.favoriteTime || "";
    ElMessage.success(row.favorited ? "已收藏" : "已取消收藏");
    loadOverview();
  });
};

const publishRow = (row: NoteRow) => {
  if (row.status === "已发布") {
    ElMessage.info("该内容已发布");
    return;
  }
  baseService.put("/note/publish", [row.id]).then(() => {
    ElMessage.success("发布成功");
    refresh();
  });
};

const deleteRow = (row: NoteRow) => {
  ElMessageBox.confirm(`确定删除「${row.title}」吗？删除后不可恢复。`, "提示", {
    type: "warning",
    confirmButtonText: "删除",
    cancelButtonText: "取消"
  })
    .then(() => {
      baseService.delete("/note", [row.id]).then(() => {
        ElMessage.success("删除成功");
        refresh();
      });
    })
    .catch(() => {
      // 取消删除
    });
};

const openView = (row: NoteRow) => {
  baseService.get(`/note/${row.id}`).then((res) => {
    Object.assign(viewRow, res.data, {
      media: res.data.media || [],
      favorited: Boolean(res.data.favorited),
      favoriteCount: Number(res.data.favoriteCount || 0),
      favoriteTime: res.data.favoriteTime || ""
    });
    viewVisible.value = true;
  });
};

onMounted(() => {
  loadOverview();
  loadHotKeywords();
  loadSearchHistory();
});
</script>

<style scoped>
.mod-note {
  padding: 4px;
}

.note-content :deep(img) {
  max-width: 100%;
  border-radius: 8px;
}

.note-content :deep(video) {
  max-width: 100%;
  border-radius: 8px;
}
</style>
