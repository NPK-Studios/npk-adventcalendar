<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import ProgressBar from './ProgressBar.vue'
import bigGiftImage from '@/assets/img/big_gift.svg'
import giftImage from '@/assets/img/gift.png'
import type { Gift, UiTexts } from '@/utils/types'

const props = defineProps<{
  gift: Gift
  progress: number
  texts: UiTexts
  claiming: boolean
  unwrapping: boolean
  shake: number
  missed: boolean
  price: number | null
}>()

const emit = defineEmits<{
  claim: []
  back: []
}>()

const shaking = ref(false)

const percent = computed(() => {
  if (props.gift.claimed || props.gift.count <= 0) return 100
  return Math.min(100, Math.floor((props.progress / props.gift.count) * 100))
})

const ready = computed(() => !props.gift.claimed && (props.missed || percent.value >= 100))
const priceLabel = computed(() => (props.price ? `$${props.price.toLocaleString('pl-PL')}` : ''))

function rattle() {
  shaking.value = false
  requestAnimationFrame(() => (shaking.value = true))
}

watch(() => props.shake, rattle)

function press() {
  if (props.claiming || props.unwrapping) return

  if (props.gift.claimed) {
    rattle()
    return
  }

  emit('claim')
}
</script>

<template>
  <section class="view">
    <button
      type="button"
      class="present"
      :class="{ ready, shake: shaking, waiting: claiming, burst: unwrapping }"
      @click="press"
      @animationend="shaking = false"
    >
      <img class="big" :src="bigGiftImage" alt="" />
      <img v-if="unwrapping" class="reward" :src="giftImage" alt="" />
    </button>

    <template v-if="missed && !gift.claimed">
      <span class="label serif gradient-white">{{ texts.missed }}</span>
      <button type="button" class="catch-up" :disabled="claiming || unwrapping" @click="press">
        {{ price ? texts.catchUp : texts.claim }}
        <b v-if="price">{{ priceLabel }}</b>
      </button>
    </template>
    <template v-else>
      <ProgressBar :percent="percent" />
      <span class="label serif gradient-white">{{ gift.claimed ? texts.claimed : gift.label }}</span>
      <p v-if="ready" class="hint">{{ texts.clickGift }}</p>
    </template>

    <button type="button" class="back" @click="emit('back')">
      {{ texts.back }}
      <kbd>Esc</kbd>
    </button>
  </section>
</template>

<style scoped>
.view {
  position: relative;
  z-index: 1;
  display: flex;
  flex: 1;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 1.1rem;
  animation: view-in 0.45s var(--ease) both;
}

.present {
  position: relative;
  border: none;
  background: none;
  cursor: pointer;
}

.big {
  display: block;
  width: 15rem;
  filter: drop-shadow(0 1.5rem 2rem rgba(0, 0, 0, 0.5));
  transition: filter 0.25s ease, transform 0.3s var(--spring);
}

.present:hover .big {
  filter: drop-shadow(0 1.5rem 2rem rgba(0, 0, 0, 0.5)) brightness(1.1);
  transform: scale(1.04);
}

.ready .big {
  animation: gift-shake 0.3s ease-in-out 0s 2, ready-pulse 1.8s ease-in-out 0.6s infinite;
}

.shake .big {
  animation: gift-shake 0.25s ease-in-out;
}

.waiting .big {
  animation: gift-shake 0.25s ease-in-out infinite;
}

.burst .big {
  animation: burst 0.6s ease-in both;
}

.reward {
  position: absolute;
  top: 50%;
  left: 50%;
  width: 9rem;
  animation: reward-in 0.7s var(--spring) 0.25s both;
}

.label {
  font-size: 1.9rem;
  font-weight: 900;
  text-align: center;
}

.hint {
  margin-top: -0.4rem;
  color: var(--muted);
  font-size: 1rem;
  font-weight: 700;
}

.catch-up {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0.8rem 1.8rem;
  border: 0.075rem solid transparent;
  border-radius: 0.4rem;
  background: var(--red-box) padding-box, var(--gold-border) border-box;
  box-shadow: 0 0.6rem 1.4rem rgba(0, 0, 0, 0.4);
  font-size: 1.1rem;
  font-weight: 900;
  cursor: pointer;
  transition: transform 0.25s var(--ease), background 0.25s ease;
}

.catch-up b {
  color: #f8e3a8;
  font-variant-numeric: tabular-nums;
}

.catch-up:hover:not(:disabled) {
  transform: translateY(-0.15rem);
  background: var(--red-box-hover) padding-box, var(--gold-border) border-box;
}

.catch-up:disabled {
  opacity: 0.6;
  cursor: default;
}

.back {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  margin-top: 0.5rem;
  padding: 0.6rem 1.4rem;
  border: 0.075rem solid transparent;
  border-radius: 0.4rem;
  background: var(--locked-box) padding-box, var(--gold-border) border-box;
  font-size: 0.95rem;
  font-weight: 800;
  cursor: pointer;
  transition: background 0.25s ease;
}

.back:hover {
  background: var(--red-box) padding-box, var(--gold-border) border-box;
}

@keyframes view-in {
  from {
    opacity: 0;
    transform: scale(0.94);
  }
}

@keyframes ready-pulse {
  0%,
  100% {
    filter: drop-shadow(0 1.5rem 2rem rgba(0, 0, 0, 0.5));
  }
  50% {
    filter: drop-shadow(0 0 2.5rem rgba(240, 199, 118, 0.55));
  }
}

@keyframes burst {
  40% {
    transform: scale(1.12);
  }
  100% {
    opacity: 0;
    transform: scale(0.6);
  }
}

@keyframes reward-in {
  from {
    opacity: 0;
    transform: translate(-50%, -50%) scale(0.3);
  }
  to {
    opacity: 1;
    transform: translate(-50%, -50%) scale(1);
  }
}
</style>
