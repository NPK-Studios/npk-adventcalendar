<script setup lang="ts">
import { computed, ref } from 'vue'
import giftImage from '@/assets/img/gift.png'
import lockImage from '@/assets/img/lock.png'
import { play } from '@/utils/sound'
import type { Gift, UiTexts } from '@/utils/types'

const props = defineProps<{
  gift: Gift
  today: number
  texts: UiTexts
  price: number | null
}>()

const emit = defineEmits<{
  select: [gift: Gift]
}>()

const shaking = ref(false)

const active = computed(() => props.gift.day === props.today)
const missed = computed(() => props.price !== null &&!props.gift.claimed && props.gift.day < props.today)
const locked = computed(() => !props.gift.claimed && !active.value && !missed.value)

function press() {
  if (active.value || missed.value) {
    emit('select', props.gift)
    return
  }

  play('locked')
  shaking.value = false
  requestAnimationFrame(() => (shaking.value = true))
}
</script>

<template>
  <button
    type="button"
    class="tile"
    :class="{ claimed: gift.claimed, locked, active, missed, shake: shaking }"
    @click="press"
    @animationend="shaking = false"
  >
    <span class="day">{{ texts.day }} {{ gift.day }}</span>
    <span class="art">
      <img class="gift" :src="giftImage" alt="" />
      <img v-if="locked" class="lock" :src="lockImage" alt="" />
    </span>
    <span v-if="active && !gift.claimed" class="badge">{{ texts.today }}</span>
    <span v-else-if="missed" class="badge missed-badge">
      {{ price ? `${texts.catchUp} $${price.toLocaleString('pl-PL')}` : texts.claim }}
    </span>
    <span v-if="gift.claimed" class="check"></span>
  </button>
</template>

<style scoped>
.tile {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  padding: 1.1rem 0.75rem 1.25rem;
  border: 0.075rem solid transparent;
  border-radius: 0.5rem;
  background: var(--locked-box) padding-box, linear-gradient(0deg, rgba(227, 189, 107, 0.08), rgba(227, 189, 107, 0.3)) border-box;
  box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.3);
  font-size: 1rem;
  font-weight: 800;
  cursor: default;
  transition:
    background 0.25s ease,
    transform 0.25s var(--ease),
    box-shadow 0.25s ease;
}

.tile::before {
  content: '';
  position: absolute;
  top: -0.2rem;
  right: 0.4rem;
  left: 0.4rem;
  z-index: 3;
  height: 0.55rem;
  border-radius: 0.3rem 0.3rem 0 0;
  background:
    linear-gradient(180deg, #ffffff, #e4ebf7) top / 100% 0.3rem no-repeat,
    radial-gradient(circle at 50% 0, #e4ebf7 0.36rem, transparent 0.4rem) 0 0 / 1.05rem 0.55rem repeat-x;
  filter: drop-shadow(0 0.1rem 0.1rem rgba(0, 0, 0, 0.25));
  pointer-events: none;
}

.day {
  position: relative;
  z-index: 2;
}

.art {
  position: relative;
  z-index: 1;
  display: grid;
  place-items: center;
  width: 5rem;
  height: 5rem;
}

.gift {
  width: 100%;
  filter: drop-shadow(0 0.4rem 0.5rem rgba(0, 0, 0, 0.4));
  transition: transform 0.3s var(--spring);
}

.lock {
  position: absolute;
  z-index: 2;
  width: 100%;
  transform: translateY(0.6rem) scale(1.15);
}

.locked {
  color: rgba(251, 243, 228, 0.5);
}

.locked .gift {
  filter: blur(0.12rem) brightness(0.5) saturate(0.6);
}

.locked::after {
  content: '';
  position: absolute;
  inset: 0;
  border-radius: 0.45rem;
  background: linear-gradient(180deg, transparent 40%, rgba(200, 220, 255, 0.06));
  pointer-events: none;
}

.missed {
  cursor: pointer;
  color: rgba(251, 243, 228, 0.8);
  background:
    repeating-linear-gradient(-45deg, rgba(200, 32, 42, 0.12) 0 0.6rem, transparent 0.6rem 1.2rem) padding-box,
    var(--locked-box) padding-box,
    linear-gradient(0deg, rgba(200, 32, 42, 0.25), rgba(240, 120, 120, 0.6)) border-box;
}

.missed .gift {
  filter: drop-shadow(0 0.4rem 0.5rem rgba(0, 0, 0, 0.4)) saturate(0.55) brightness(0.8);
}

.missed:hover {
  transform: translateY(-0.25rem);
}

.missed:hover .gift {
  filter: drop-shadow(0 0.4rem 0.5rem rgba(0, 0, 0, 0.4));
  transform: scale(1.08) rotate(-4deg);
}

.badge.missed-badge {
  background: linear-gradient(180deg, #e0454c 0%, #8f1016 100%);
  color: var(--cream);
}

.claimed {
  background:
    linear-gradient(90deg, transparent calc(50% - 0.35rem), rgba(227, 189, 107, 0.22) calc(50% - 0.35rem) calc(50% + 0.35rem), transparent calc(50% + 0.35rem)) padding-box,
    var(--green-box) padding-box,
    var(--green-border) border-box;
}

.active {
  cursor: pointer;
  background:
    linear-gradient(90deg, transparent calc(50% - 0.45rem), rgba(240, 199, 118, 0.55) calc(50% - 0.45rem) calc(50% + 0.45rem), transparent calc(50% + 0.45rem)) padding-box,
    linear-gradient(0deg, transparent calc(42% - 0.45rem), rgba(240, 199, 118, 0.55) calc(42% - 0.45rem) calc(42% + 0.45rem), transparent calc(42% + 0.45rem)) padding-box,
    var(--red-box) padding-box,
    var(--gold-border) border-box;
  box-shadow:
    0 0 0 0.12rem rgba(240, 199, 118, 0.35),
    0 0.8rem 1.6rem rgba(0, 0, 0, 0.45);
}

.active:hover {
  transform: translateY(-0.25rem);
  background:
    linear-gradient(90deg, transparent calc(50% - 0.45rem), rgba(240, 199, 118, 0.65) calc(50% - 0.45rem) calc(50% + 0.45rem), transparent calc(50% + 0.45rem)) padding-box,
    linear-gradient(0deg, transparent calc(42% - 0.45rem), rgba(240, 199, 118, 0.65) calc(42% - 0.45rem) calc(42% + 0.45rem), transparent calc(42% + 0.45rem)) padding-box,
    var(--red-box-hover) padding-box,
    var(--gold-border) border-box;
}

.active:hover .gift {
  transform: scale(1.08) rotate(-4deg);
}

.claimed.active {
  background:
    linear-gradient(90deg, transparent calc(50% - 0.35rem), rgba(227, 189, 107, 0.3) calc(50% - 0.35rem) calc(50% + 0.35rem), transparent calc(50% + 0.35rem)) padding-box,
    var(--green-box) padding-box,
    var(--gold-border) border-box;
}

.claimed.active:hover {
  background:
    linear-gradient(90deg, transparent calc(50% - 0.35rem), rgba(227, 189, 107, 0.3) calc(50% - 0.35rem) calc(50% + 0.35rem), transparent calc(50% + 0.35rem)) padding-box,
    var(--green-box-hover) padding-box,
    var(--gold-border) border-box;
}

.badge {
  position: absolute;
  top: -0.8rem;
  left: 50%;
  z-index: 4;
  padding: 0.1rem 0.7rem;
  border-radius: 0.25rem;
  background: linear-gradient(180deg, #f8e3a8 0%, #c99a45 100%);
  box-shadow: 0 0.2rem 0.5rem rgba(0, 0, 0, 0.35);
  color: #4a1206;
  font-size: 0.75rem;
  font-weight: 900;
  white-space: nowrap;
  transform: translateX(-50%);
}

.check {
  position: absolute;
  top: 0.55rem;
  right: 0.5rem;
  z-index: 2;
  width: 1.3rem;
  height: 1.3rem;
  border-radius: 50%;
  background: linear-gradient(180deg, #f8e3a8 0%, #c99a45 100%);
  box-shadow: 0 0.15rem 0.35rem rgba(0, 0, 0, 0.35);
}

.check::after {
  content: '';
  position: absolute;
  top: 0.28rem;
  left: 0.47rem;
  width: 0.3rem;
  height: 0.55rem;
  border: solid #3a2205;
  border-width: 0 0.14rem 0.14rem 0;
  transform: rotate(45deg);
}

.shake .art {
  animation: gift-shake 0.25s ease-in-out;
}

.active:not(.claimed) .gift {
  animation: gift-shake 0.3s ease-in-out 2.4s 2;
}
</style>
