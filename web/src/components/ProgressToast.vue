<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue'
import ProgressBar from './ProgressBar.vue'
import giftImage from '@/assets/img/gift.png'
import type { TaskProgress, UiTexts } from '@/utils/types'

const props = defineProps<{
  progress: TaskProgress
  texts: UiTexts
}>()

const toPercent = (value: number) =>
  props.progress.count > 0 ? Math.min(100, Math.floor((value / props.progress.count) * 100)) : 0

const percent = ref(toPercent(props.progress.last))
let timer: ReturnType<typeof setInterval> | undefined

onMounted(() => {
  const target = toPercent(props.progress.value)

  timer = setInterval(() => {
    if (percent.value >= target) {
      clearInterval(timer)
      return
    }

    percent.value++
  }, 15)
})

onUnmounted(() => clearInterval(timer))
</script>

<template>
  <div class="toast">
    <img class="icon" :src="giftImage" alt="" />
    <div class="body">
      <div class="header">
        <span class="gradient-white">{{ progress.label }}</span>
        <span class="day">
          <span class="gradient-gold">{{ texts.dayUppercase }}</span>
          <span class="gradient-red">{{ progress.day }}</span>
        </span>
      </div>
      <ProgressBar :percent="percent" small />
    </div>
  </div>
</template>

<style scoped>
.toast {
  display: flex;
  align-items: center;
  gap: 0.9rem;
  width: 25rem;
  padding: 0.9rem 1rem;
  border: 0.075rem solid transparent;
  border-radius: 0.5rem;
  background: var(--pine) padding-box, var(--gold-border) border-box;
  box-shadow: 0 0.8rem 2rem rgba(0, 0, 0, 0.45);
}

.icon {
  width: 3rem;
  flex-shrink: 0;
  filter: drop-shadow(0 0.3rem 0.4rem rgba(0, 0, 0, 0.4));
}

.body {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 0.6rem;
  min-width: 0;
}

.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  font-size: 1.05rem;
  font-weight: 1000;
}

.day {
  display: flex;
  gap: 0.35rem;
}
</style>
