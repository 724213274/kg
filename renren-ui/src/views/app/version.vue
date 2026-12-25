<template>
  <div class="mod-app-version">
    <div class="mb-4 flex items-start justify-between gap-4">
      <div>
        <div class="text-xl font-semibold text-[#303133]">APP版本控制</div>
        <div class="mt-1 text-sm text-[#909399]">
          管理 Android APP 版本号、APK 下载地址、更新说明与强制更新策略；App 启动时从已发布版本自动检查更新。
        </div>
      </div>
      <el-button type="primary" @click="openCreate">新增版本</el-button>
    </div>

    <el-card shadow="never" class="!border-0" :body-style="{ padding: '0' }">
      <div class="flex items-center justify-between border-b border-[#ebeef5] px-5 py-4">
        <div class="text-base font-semibold">
          版本列表
          <small class="ml-2 text-xs font-normal text-[#909399]">同一时间仅保留一个已发布版本</small>
        </div>
      </div>

      <el-form :inline="true" :model="dataForm" class="flex flex-wrap items-center gap-3 px-5 py-3">
        <el-form-item class="!mb-0">
          <el-input
            v-model="dataForm.keyword"
            class="w-[240px]"
            placeholder="搜索版本号、文件名或更新说明"
            clearable
            @keyup.enter="search"
          />
        </el-form-item>
        <el-form-item class="!mb-0">
          <el-select v-model="dataForm.status" class="w-[130px]" placeholder="全部状态" clearable>
            <el-option label="全部状态" value="" />
            <el-option label="已发布" :value="1" />
            <el-option label="草稿" :value="0" />
          </el-select>
        </el-form-item>
        <el-button type="primary" @click="search">查询</el-button>
        <el-button @click="resetSearch">重置</el-button>
      </el-form>

      <div class="px-5 pb-4">
        <el-table v-loading="loading" :data="dataList" row-key="id" class="w-full">
          <el-table-column label="版本号" width="120">
            <template #default="{ row }">
              <span class="font-semibold text-[#303133]">v{{ row.versionName }}</span>
            </template>
          </el-table-column>
          <el-table-column label="下载地址" min-width="300">
            <template #default="{ row }">
              <div class="flex items-center gap-2">
                <a
                  :href="row.downloadUrl"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="max-w-[320px] truncate text-[#409eff] hover:underline"
                >
                  {{ row.downloadUrl }}
                </a>
                <el-button link type="primary" size="small" @click="copyUrl(row.downloadUrl)">复制</el-button>
              </div>
            </template>
          </el-table-column>
          <el-table-column label="APK 文件" min-width="170">
            <template #default="{ row }">
              <div class="truncate text-[#606266]">{{ row.fileName || '-' }}</div>
              <div v-if="row.fileSize" class="text-xs text-[#909399]">{{ formatSize(row.fileSize) }}</div>
            </template>
          </el-table-column>
          <el-table-column label="强制更新" width="96" align="center">
            <template #default="{ row }">
              <el-tag :type="row.forceUpdate === 1 ? 'danger' : 'info'" effect="light" round>
                {{ row.forceUpdate === 1 ? '强制' : '可选' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="更新说明" min-width="200" show-overflow-tooltip>
            <template #default="{ row }">
              <span class="text-[#606266]">{{ row.releaseNotes || '-' }}</span>
            </template>
          </el-table-column>
          <el-table-column label="状态" width="100" align="center">
            <template #default="{ row }">
              <el-tag :type="row.status === 1 ? 'success' : 'warning'" effect="light" round>
                {{ row.status === 1 ? '已发布' : '草稿' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="更新时间" width="165">
            <template #default="{ row }">{{ formatDateTime(row.updateDate || row.createDate) }}</template>
          </el-table-column>
          <el-table-column label="操作" width="240" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
              <el-button v-if="row.status !== 1" link type="success" @click="publishRow(row)">发布</el-button>
              <el-button v-else link type="warning" @click="unpublishRow(row)">下架</el-button>
              <el-button link type="danger" @click="deleteRow(row)">删除</el-button>
            </template>
          </el-table-column>
          <template #empty>
            <div class="py-10 text-sm text-[#909399]">暂无版本记录，点击右上角“新增版本”上传 APK</div>
          </template>
        </el-table>

        <Pagination
          :page="page"
          :limit="limit"
          :total="total"
          @size-change="pageSizeChange"
          @current-change="pageCurrentChange"
        />
      </div>
    </el-card>

    <VersionForm ref="versionFormRef" @refreshDataList="refresh" />
  </div>
</template>

<script lang="ts" setup>
import { onMounted, reactive, ref } from "vue";
import { ElMessage, ElMessageBox } from "element-plus";
import baseService from "@/service/baseService";
import Pagination from "@/components/pagination/index.vue";
import VersionForm from "./version-add-or-update.vue";

interface AppVersionRow {
  id: string;
  versionName: string;
  downloadUrl: string;
  fileName?: string;
  fileSize?: number | string;
  releaseNotes?: string;
  forceUpdate?: number;
  status?: number;
  createDate?: string;
  updateDate?: string;
}

const loading = ref(false);
const dataList = ref<AppVersionRow[]>([]);
const page = ref(1);
const limit = ref(10);
const total = ref(0);
const dataForm = reactive<{ keyword: string; status: number | string }>({
  keyword: "",
  status: ""
});
const versionFormRef = ref<{ init: (id?: string) => void }>();

const fetchList = () => {
  loading.value = true;
  baseService
    .get("/app/version/page", {
      page: page.value,
      limit: limit.value,
      keyword: dataForm.keyword || undefined,
      status: dataForm.status === "" ? undefined : dataForm.status
    })
    .then((res) => {
      dataList.value = res.data?.list || [];
      total.value = Number(res.data?.total || 0);
    })
    .finally(() => {
      loading.value = false;
    });
};

const refresh = () => {
  page.value = 1;
  fetchList();
};

const search = () => {
  page.value = 1;
  fetchList();
};

const resetSearch = () => {
  dataForm.keyword = "";
  dataForm.status = "";
  search();
};

const pageSizeChange = (value: number) => {
  limit.value = value;
  page.value = 1;
  fetchList();
};

const pageCurrentChange = (value: number) => {
  page.value = value;
  fetchList();
};

const openCreate = () => versionFormRef.value?.init();
const openEdit = (row: AppVersionRow) => versionFormRef.value?.init(row.id);

const publishRow = (row: AppVersionRow) => {
  ElMessageBox.confirm(
    `确定发布 v${row.versionName} 吗？发布后 App 将检查到此版本，其他已发布版本会自动变为草稿。`,
    "发布版本",
    {
      type: "warning",
      confirmButtonText: "发布",
      cancelButtonText: "取消"
    }
  )
    .then(() => {
      baseService.put(`/app/version/${row.id}/publish`).then(() => {
        ElMessage.success("版本已发布");
        fetchList();
      });
    })
    .catch(() => {});
};

const unpublishRow = (row: AppVersionRow) => {
  ElMessageBox.confirm(`确定下架 v${row.versionName} 吗？下架后 App 将不再检查到此版本。`, "下架版本", {
    type: "warning",
    confirmButtonText: "下架",
    cancelButtonText: "取消"
  })
    .then(() => {
      baseService.put(`/app/version/${row.id}/unpublish`).then(() => {
        ElMessage.success("版本已下架");
        fetchList();
      });
    })
    .catch(() => {});
};

const deleteRow = (row: AppVersionRow) => {
  ElMessageBox.confirm(`确定删除 v${row.versionName} 吗？删除后不可恢复。`, "提示", {
    type: "warning",
    confirmButtonText: "删除",
    cancelButtonText: "取消"
  })
    .then(() => {
      baseService.delete("/app/version", [row.id]).then(() => {
        ElMessage.success("删除成功");
        fetchList();
      });
    })
    .catch(() => {});
};

const copyUrl = async (url: string) => {
  try {
    await navigator.clipboard.writeText(url);
    ElMessage.success("下载地址已复制");
  } catch {
    ElMessage.warning("复制失败，请手动复制下载地址");
  }
};

const formatSize = (value?: number | string) => {
  const size = Number(value || 0);
  if (!size) return "-";
  if (size >= 1024 * 1024) return `${(size / 1024 / 1024).toFixed(1)} MB`;
  if (size >= 1024) return `${(size / 1024).toFixed(1)} KB`;
  return `${size} B`;
};

const formatDateTime = (value?: string) => {
  if (!value) return "-";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return String(value).replace("T", " ").slice(0, 16);
  const pad = (num: number) => String(num).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
};

onMounted(fetchList);
</script>

<style scoped>
.mod-app-version {
  padding: 4px;
}
</style>
