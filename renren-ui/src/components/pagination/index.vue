<template>
  <el-pagination
    :current-page="props.page"
    :page-sizes="props.pageSizes"
    :page-size="props.limit"
    :total="props.total"
    :layout="props.layout"
    @size-change="handleSizeChange"
    @current-change="handleCurrentChange"
  />
</template>

<script lang="ts" setup>
const props = withDefaults(
  defineProps<{
    page: number;
    limit: number;
    total: number;
    pageSizes?: number[];
    layout?: string;
  }>(),
  {
    pageSizes: () => [10, 20, 50, 100],
    layout: "total, sizes, prev, pager, next, jumper"
  }
);

const emit = defineEmits<{
  (e: "size-change", value: number): void;
  (e: "current-change", value: number): void;
}>();

const handleSizeChange = (value: number) => {
  emit("size-change", value);
};

const handleCurrentChange = (value: number) => {
  emit("current-change", value);
};
</script>
