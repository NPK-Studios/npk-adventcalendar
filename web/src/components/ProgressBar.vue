<script setup lang="ts">
defineProps<{
  percent: number
  small?: boolean
}>()
</script>

<template>
  <div class="progress" :class="{ small }">
    <div v-show="percent > 0" class="fill" :style="{ width: `${percent}%` }"></div>
    <span>{{ percent }}%</span>
  </div>
</template>

<style scoped>
.progress {
  position: relative;
  width: 30rem;
  height: 2.75rem;
  padding: 0.125rem;
  border-radius: 2rem;
  background: rgba(0, 0, 0, 0.3);
  box-shadow: inset 0 0 0 0.06rem var(--line);
}

.progress > span {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  font-size: 0.95rem;
  font-weight: 800;
  text-shadow: 0 0.1rem 0.3rem rgba(0, 0, 0, 0.6);
}

.fill {
  min-width: 2.5rem;
  height: 100%;
  border: 0.1rem solid transparent;
  border-radius: 2rem;
  background: var(--progress-fill) padding-box, var(--progress-border) border-box;
  box-shadow: inset 0 0.15rem 0.3rem rgba(255, 255, 255, 0.18);
  transition: width 0.5s var(--ease);
}

.small {
  width: 100%;
  height: 1.75rem;
}

.small > span {
  font-size: 0.75rem;
}

.small .fill {
  min-width: 1.5rem;
  border-width: 0.06rem;
}
</style>
