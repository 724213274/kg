<template>
  <el-card shadow="never" class="aui-card--fill">
    <div class="mod-home">
      <img class="mod-home__poster rounded-2xl" :src="poster" alt="努力，努力，再努力" />
    </div>
  </el-card>
</template>

<script setup lang="ts">
import poster from "@/assets/images/exam-poster.png";
</script>

<style scoped>
.mod-home {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: calc(100vh - 200px);
  padding: 8px;
  overflow: hidden;
}

.mod-home__poster {
  display: block;
  width: 100%;
  /* max-width: 1600px; */
  height: auto;
  box-shadow: 0 18px 40px rgba(23, 63, 82, 0.14);
  animation: poster-enter 0.8s ease-out both, poster-float 6s ease-in-out 0.8s infinite;
}

@keyframes poster-enter {
  from {
    opacity: 0;
    transform: translateY(18px) scale(0.985);
  }

  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

@keyframes poster-float {
  0%,
  100% {
    transform: translateY(0);
  }

  50% {
    transform: translateY(-8px);
  }
}
</style>
