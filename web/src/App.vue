<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import GiftTile from './components/GiftTile.vue'
import Bauble from './components/Bauble.vue'
import GiftView from './components/GiftView.vue'
import ProgressBar from './components/ProgressBar.vue'
import ProgressToast from './components/ProgressToast.vue'
import bigGiftImage from './assets/img/big_gift.svg'
import giftImage from './assets/img/gift.png'
import snowBorderImage from './assets/img/snow_border.png'
import snowflakeImage from './assets/img/snowflake.png'
import { fetchNui, isBrowser } from './utils/nui'
import { configureSounds, play } from './utils/sound'
import type { CalendarData, NuiMessage, TaskProgress, UiTexts } from './utils/types'

interface Toast {
  id: number
  progress: TaskProgress
}

const texts = ref<UiTexts>({
  advent: 'ADWENTOWY',
  calendar: 'KALENDARZ',
  day: 'Dzień',
  dayUppercase: 'DZIEŃ',
  today: 'dziś',
  claimed: 'ODEBRANO',
  clickGift: 'Kliknij prezent, aby go odebrać',
  back: 'Wróć',
  missed: 'ZALEGŁY PREZENT',
  catchUp: 'Nadrób za',
  claim: 'Odbierz',
  nextGift: 'następny za',
  bonus: 'Prezent główny',
  bonusHint: 'Odbierz wszystkie 24 prezenty',
})

const visible = ref(false)
const calendar = ref<CalendarData | null>(null)
const selected = ref<number | null>(null)
const claiming = ref(false)
const unwrapping = ref(false)
const shake = ref(0)
const bonusShake = ref(false)
const nextIn = ref(0)
const toasts = ref<Toast[]>([])
let toastId = 0
let clock: ReturnType<typeof setInterval> | undefined

const bulbs = ['#e0353d', '#f0c776', '#3fbf6a', '#fbf3e4']
const flakes = Array.from({ length: 40 }, () => ({
  left: `${Math.random() * 100}%`,
  size: `${0.2 + Math.random() * 0.35}rem`,
  duration: `${9 + Math.random() * 9}s`,
  delay: `${-Math.random() * 18}s`,
  opacity: 0.25 + Math.random() * 0.5,
}))

const selectedGift = computed(() => calendar.value?.gifts.find((gift) => gift.day === selected.value))
const viewing = computed(() => !!selectedGift.value)
const missed = computed(() => !!selectedGift.value && selectedGift.value.day < (calendar.value?.today ?? 0))
const busy = computed(() => claiming.value || unwrapping.value)
const catchUpPrice = computed(() => (calendar.value?.catchUp ? calendar.value.catchUp.price : null))
const claimedCount = computed(() => calendar.value?.gifts.filter((gift) => gift.claimed).length ?? 0)
const bonusClaimed = computed(() => !!calendar.value?.bonus && calendar.value.bonus.claimed)
const bonusReady = computed(() => !!calendar.value?.bonus && !bonusClaimed.value && claimedCount.value >= 24)
const showCountdown = computed(() => !!calendar.value && calendar.value.today < 24 && nextIn.value > 0)
const todayGift = computed(() => calendar.value?.gifts.find((gift) => gift.day === calendar.value?.today))
const todayPercent = computed(() => {
  const gift = todayGift.value
  if (!gift || !calendar.value) return 0
  if (gift.claimed || gift.count <= 0) return 100
  return Math.min(100, Math.floor((calendar.value.progress / gift.count) * 100))
})

const countdown = computed(() => {
  const total = nextIn.value
  return [Math.floor(total / 3600), Math.floor((total % 3600) / 60), total % 60]
    .map((part) => String(part).padStart(2, '0'))
    .join(':')
})

function close() {
  if (!visible.value || busy.value) return

  visible.value = false
  selected.value = null
  fetchNui('close')
}

function back() {
  if (!busy.value) selected.value = null
}

function select(day: number) {
  selected.value = day
  play('select')
}

async function claim() {
  const gift = selectedGift.value
  if (!gift || gift.claimed || busy.value) return

  claiming.value = true
  const success = await fetchNui<boolean>('claim', { day: gift.day })
  claiming.value = false

  if (!success) {
    shake.value++
    play('locked')
    return
  }

  play('claim')
  unwrapping.value = true
  setTimeout(() => {
    unwrapping.value = false
    selected.value = null
    gift.claimed = true
  }, 1400)
}

async function claimBonus() {
  const bonus = calendar.value?.bonus
  if (!bonus || bonus.claimed || busy.value) return

  if (!bonusReady.value) {
    bonusShake.value = false
    requestAnimationFrame(() => (bonusShake.value = true))
    play('locked')
    return
  }

  claiming.value = true
  const success = await fetchNui<boolean>('claimBonus')
  claiming.value = false

  if (success) {
    bonus.claimed = true
    play('claim')
  } else {
    play('locked')
  }
}

function showToast(progress: TaskProgress, timeout: number) {
  const id = ++toastId
  toasts.value.unshift({ id, progress })
  setTimeout(() => {
    toasts.value = toasts.value.filter((toast) => toast.id !== id)
  }, timeout)
}

function onMessage(event: MessageEvent<NuiMessage>) {
  const data = event.data

  if (data.action === 'open') {
    configureSounds(data.sounds)
    texts.value = data.texts
    calendar.value = data.calendar
    nextIn.value = data.calendar.nextIn ?? 0
    selected.value = null
    claiming.value = false
    unwrapping.value = false
    visible.value = true
    play('open')
  } else if (data.action === 'progress') {
    texts.value = data.texts
    showToast(data.progress, data.timeout)

    if (calendar.value?.today === data.progress.day) calendar.value.progress = data.progress.value
  }
}

function onKeydown(event: KeyboardEvent) {
  if (!visible.value || (event.key !== 'Escape' && event.key !== 'Backspace')) return

  if (viewing.value) back()
  else close()
}

onMounted(() => {
  window.addEventListener('message', onMessage)
  window.addEventListener('keydown', onKeydown)
  clock = setInterval(() => {
    if (nextIn.value > 0) nextIn.value--
  }, 1000)

  if (isBrowser()) {
    window.postMessage({
      action: 'open',
      texts: { ...texts.value },
      calendar: {
        today: 7,
        progress: 4,
        nextIn: 5 * 3600 + 12 * 60 + 33,
        catchUp: { price: 5000 },
        bonus: { claimed: false },
        gifts: Array.from({ length: 24 }, (_, i) => ({
          day: i + 1,
          label: 'Zjedz 10 burgerów',
          count: 10,
          claimed: i < 6 && i !== 2,
        })),
      },
    })
    window.postMessage({
      action: 'progress',
      texts: { ...texts.value },
      timeout: 7500,
      progress: { day: 7, label: 'Zjedz 10 burgerów', last: 3, value: 4, count: 10 },
    })
  }
})

onUnmounted(() => {
  window.removeEventListener('message', onMessage)
  window.removeEventListener('keydown', onKeydown)
  clearInterval(clock)
})
</script>

<template>
  <Transition name="calendar" :duration="{ enter: 1400, leave: 400 }">
    <div v-if="visible && calendar" class="wrapper">
      <div class="stage">
        <img class="flake flake-a" :src="snowflakeImage" alt="" />
        <img class="flake flake-b" :src="snowflakeImage" alt="" />
        <img class="flake flake-c" :src="snowflakeImage" alt="" />

        <div class="calendar">
          <aside class="side">

            <div class="title serif">
              <span class="gradient-gold">{{ texts.advent }}</span>
              <span class="gradient-white">{{ texts.calendar }}</span>
            </div>

            <div class="today">
              <Bauble :value="calendar.today" />
              <span class="today-text">
                <span class="gradient-gold">{{ texts.dayUppercase }} {{ calendar.today }}</span>
                <small v-if="showCountdown">{{ texts.nextGift }}</small>
                <b v-if="showCountdown">{{ countdown }}</b>
              </span>
            </div>

            <div v-if="todayGift" class="card task" :class="{ done: todayGift.claimed }">
              <div class="card-head">
                <img :src="giftImage" alt="" />
                <span>{{ todayGift.claimed ? texts.claimed : todayGift.label }}</span>
              </div>
              <ProgressBar :percent="todayPercent" small />
              <button
                type="button"
                class="card-button"
                :disabled="todayGift.claimed || viewing"
                @click="select(todayGift.day)"
              >
                {{ todayGift.claimed ? texts.claimed : texts.claim }}
              </button>
            </div>

            <button
              v-if="calendar.bonus"
              type="button"
              class="card bonus"
              :class="{ ready: bonusReady, done: bonusClaimed, shake: bonusShake }"
              @click="claimBonus"
              @animationend="bonusShake = false"
            >
              <div class="card-head">
                <img :src="giftImage" alt="" />
                <span class="bonus-text">
                  <span class="serif gradient-gold">{{ texts.bonus }}</span>
                  <small>{{ bonusClaimed ? texts.claimed : bonusReady ? texts.claim : texts.bonusHint }}</small>
                </span>
                <span class="bonus-count">{{ Math.min(claimedCount, 24) }}/24</span>
              </div>
              <ProgressBar :percent="Math.round((Math.min(claimedCount, 24) / 24) * 100)" small />
            </button>

            <img class="side-gift" :src="bigGiftImage" alt="" />
          </aside>

          <div class="divider"></div>

          <main class="board">
            <div class="snowfall">
              <i
                v-for="(flake, index) in flakes"
                :key="index"
                :style="{
                  left: flake.left,
                  width: flake.size,
                  height: flake.size,
                  opacity: flake.opacity,
                  animationDuration: flake.duration,
                  animationDelay: flake.delay,
                }"
              ></i>
            </div>

            <svg class="garland" viewBox="0 0 1000 46" aria-hidden="true">
              <path d="M0 2 Q50 30 100 2 Q150 30 200 2 Q250 30 300 2 Q350 30 400 2 Q450 30 500 2 Q550 30 600 2 Q650 30 700 2 Q750 30 800 2 Q850 30 900 2 Q950 30 1000 2" />
              <g v-for="n in 10" :key="n" :transform="`translate(${n * 100 - 50} 17)`">
                <rect x="-3.5" y="0" width="7" height="6" rx="1.5" fill="#9a7535" />
                <ellipse cx="0" cy="15" rx="7" ry="10" :fill="bulbs[(n - 1) % bulbs.length]" />
                <ellipse cx="-2.4" cy="11" rx="1.8" ry="3.2" fill="#fff" opacity="0.55" />
              </g>
            </svg>

            <GiftView
              v-if="selectedGift"
              :gift="selectedGift"
              :progress="calendar.progress"
              :missed="missed"
              :price="catchUpPrice"
              :texts="texts"
              :claiming="claiming"
              :unwrapping="unwrapping"
              :shake="shake"
              @claim="claim"
              @back="back"
            />
            <div v-show="!viewing" class="grid">
              <GiftTile
                v-for="(gift, index) in calendar.gifts"
                :key="gift.day"
                :style="{ '--i': index }"
                :gift="gift"
                :today="calendar.today"
                :texts="texts"
                :price="catchUpPrice"
                @select="select($event.day)"
              />
            </div>
          </main>

          <img class="snow-border" :src="snowBorderImage" alt="" />
        </div>
      </div>
    </div>
  </Transition>

  <TransitionGroup name="toast" tag="div" class="toasts">
    <ProgressToast v-for="toast in toasts" :key="toast.id" :progress="toast.progress" :texts="texts" />
  </TransitionGroup>
</template>

<style scoped>
.wrapper {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
}

.stage {
  position: relative;
}

.calendar {
  position: relative;
  isolation: isolate;
  display: grid;
  grid-template-columns: 21rem 0.55rem 1fr;
  width: 80rem;
  height: 50rem;
  overflow: hidden;
  border: 0.2rem solid transparent;
  border-radius: 1rem;
  background: var(--pine) padding-box, var(--gold-border) border-box;
  box-shadow: 0 2.5rem 6rem rgba(0, 0, 0, 0.65);
}

.side {
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
  gap: 1.2rem;
  padding: 2.2rem 1.6rem 3.2rem;
  background:
    radial-gradient(circle, rgba(251, 243, 228, 0.05) 0.08rem, transparent 0.1rem) 0 0 / 1.4rem 1.4rem,
    radial-gradient(ellipse at 30% 0%, #9c1d26 0%, #5a0c12 55%, #2c0508 100%);
}

.divider {
  z-index: 1;
  background: var(--candy);
  box-shadow:
    -0.3rem 0 0.8rem rgba(0, 0, 0, 0.35),
    0.3rem 0 0.8rem rgba(0, 0, 0, 0.35);
}

.board {
  position: relative;
  display: flex;
  flex-direction: column;
  padding: 3.4rem 1.8rem 4.6rem;
  background: radial-gradient(circle, rgba(251, 243, 228, 0.045) 0.08rem, transparent 0.1rem) 0 0 / 1.5rem 1.5rem;
}

.title {
  display: flex;
  flex-direction: column;
  line-height: 1;
}

.title > span:first-child {
  font-size: 1.25rem;
  font-style: italic;
  font-weight: 700;
  letter-spacing: 0.06em;
}

.title > span:last-child {
  font-size: 2.55rem;
  font-weight: 900;
}

.today {
  display: flex;
  align-items: center;
  gap: 1rem;
  margin-top: 0.4rem;
}

.today-text {
  display: flex;
  flex-direction: column;
  gap: 0.1rem;
  font-size: 1.15rem;
  font-weight: 900;
  letter-spacing: 0.06em;
}

.today-text small,
.bonus small {
  color: var(--muted);
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 0;
}

.today-text b {
  color: var(--cream);
  font-size: 1.5rem;
  font-weight: 900;
  letter-spacing: 0.02em;
  font-variant-numeric: tabular-nums;
}

.card {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  width: 100%;
  padding: 0.9rem 1rem 1rem;
  border: 0.075rem solid var(--line);
  border-radius: 0.6rem;
  background: rgba(0, 0, 0, 0.28);
  text-align: left;
}

.card-head {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  font-size: 1rem;
  font-weight: 900;
}

.card-head img {
  width: 2.6rem;
  flex-shrink: 0;
  filter: drop-shadow(0 0.3rem 0.4rem rgba(0, 0, 0, 0.4));
}

.card-button {
  padding: 0.55rem;
  border: 0.075rem solid transparent;
  border-radius: 0.4rem;
  background: var(--green-box) padding-box, var(--gold-border) border-box;
  font-size: 0.95rem;
  font-weight: 900;
  cursor: pointer;
  transition: background 0.25s ease;
}

.card-button:hover:not(:disabled) {
  background: var(--green-box-hover) padding-box, var(--gold-border) border-box;
}

.card-button:disabled {
  opacity: 0.55;
  cursor: default;
}

.side-gift {
  width: 10rem;
  margin: auto auto 0;
  filter: drop-shadow(0 1.2rem 1.4rem rgba(0, 0, 0, 0.45));
}

.bonus {
  cursor: pointer;
  transition: transform 0.25s var(--ease), background 0.25s ease;
}

.bonus img {
  filter: grayscale(0.7) brightness(0.7);
}

.bonus-text {
  display: flex;
  flex: 1;
  flex-direction: column;
  line-height: 1.15;
}

.bonus-text > span {
  font-size: 1.1rem;
}

.bonus-count {
  padding: 0.15rem 0.5rem;
  border-radius: 0.25rem;
  background: rgba(0, 0, 0, 0.35);
  color: var(--gold);
  font-size: 0.85rem;
  font-variant-numeric: tabular-nums;
}

.bonus.ready {
  border-color: rgba(240, 199, 118, 0.7);
  background: rgba(240, 199, 118, 0.12);
}

.bonus.ready img,
.bonus.done img {
  filter: drop-shadow(0 0.3rem 0.4rem rgba(0, 0, 0, 0.4));
}

.bonus.ready img {
  animation: gift-shake 0.3s ease-in-out 1s 2;
}

.bonus.ready:hover {
  transform: translateY(-0.15rem);
}

.bonus.done {
  cursor: default;
}

.bonus.shake img {
  animation: gift-shake 0.25s ease-in-out;
}

.snowfall {
  position: absolute;
  inset: 0;
  z-index: 0;
  overflow: hidden;
  pointer-events: none;
}

.snowfall > i {
  position: absolute;
  top: -1rem;
  border-radius: 50%;
  background: #fff;
  animation: fall linear infinite;
}

.garland {
  position: absolute;
  top: -0.2rem;
  left: 0;
  z-index: 1;
  width: 100%;
  pointer-events: none;
}

.garland path {
  fill: none;
  stroke: #4d7a5c;
  stroke-width: 2;
}

.grid {
  z-index: 1;
  display: grid;
  flex: 1;
  grid-template-columns: repeat(6, 1fr);
  grid-template-rows: repeat(4, 1fr);
  gap: 0.9rem;
  margin-top: 0.6rem;
}

.snow-border {
  position: absolute;
  bottom: 0;
  left: 0;
  z-index: 2;
  width: 100%;
  height: 7rem;
  pointer-events: none;
}

.flake {
  position: absolute;
  pointer-events: none;
}

.flake-a,
.flake-b,
.flake-c {
  z-index: 3;
  filter: drop-shadow(0 0.8rem 1rem rgba(0, 0, 0, 0.45));
  animation: drift 7s ease-in-out infinite;
}

.flake-a {
  top: -3.4rem;
  right: -3.4rem;
  width: 8.5rem;
}

.flake-b {
  top: 5.6rem;
  right: -2rem;
  width: 4rem;
  animation-delay: -2.5s;
}

.flake-c {
  bottom: -3.6rem;
  left: -3.6rem;
  width: 9rem;
  animation-delay: -4.5s;
}

.toasts {
  position: absolute;
  top: 1.5rem;
  right: 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
}

.calendar-enter-active .calendar {
  animation: calendar-in 0.75s var(--ease) both;
}

.calendar-leave-active .stage {
  animation: calendar-out 0.35s ease-in both;
}

.calendar-enter-active .side > * {
  animation: side-in 0.6s var(--ease) both;
}

.calendar-enter-active .side > :nth-child(2) {
  animation-delay: 0.15s;
}

.calendar-enter-active .side > :nth-child(3) {
  animation-delay: 0.22s;
}

.calendar-enter-active .side > :nth-child(4) {
  animation-delay: 0.29s;
}

.calendar-enter-active .side > :nth-child(5) {
  animation-delay: 0.36s;
}

.calendar-enter-active .garland {
  animation: garland-in 0.7s var(--ease) 0.2s both;
}

.calendar-enter-active .snow-border {
  animation: snow-in 0.9s var(--ease) 0.15s both;
}

.calendar-enter-active .flake {
  animation: flake-in 1s var(--ease) both;
}

.calendar-enter-active .flake-b {
  animation-delay: 0.12s;
}

.calendar-enter-active .flake-c {
  animation-delay: 0.2s;
}

.calendar-enter-active .grid > .tile {
  animation: tile-in 0.55s var(--spring) both;
  animation-delay: calc(var(--i) * 25ms + 300ms);
}

.toast-enter-active,
.toast-leave-active {
  transition:
    transform 0.7s var(--ease),
    opacity 0.7s var(--ease);
}

.toast-enter-from,
.toast-leave-to {
  opacity: 0;
  transform: translateX(120%);
}

.toast-move {
  transition: transform 0.4s var(--ease);
}

@keyframes fall {
  to {
    transform: translate3d(2rem, 52rem, 0);
  }
}

@keyframes drift {
  0%,
  100% {
    transform: translateY(-0.3rem) rotate(-4deg);
  }
  50% {
    transform: translateY(0.3rem) rotate(4deg);
  }
}

@keyframes calendar-in {
  0% {
    opacity: 0;
    transform: translateY(3rem) scale(0.92);
  }
  30% {
    opacity: 1;
  }
  100% {
    transform: none;
  }
}

@keyframes calendar-out {
  to {
    opacity: 0;
    transform: translateY(2rem) scale(0.96);
  }
}

@keyframes side-in {
  from {
    opacity: 0;
    transform: translateX(-1.5rem);
  }
}

@keyframes garland-in {
  from {
    opacity: 0;
    transform: translateY(-1.5rem);
  }
}

@keyframes snow-in {
  from {
    transform: translateY(100%);
  }
}

@keyframes tile-in {
  from {
    opacity: 0;
    transform: translateY(1.25rem) scale(0.75);
  }
}

@keyframes flake-in {
  from {
    opacity: 0;
    transform: scale(0.4) rotate(-90deg);
  }
}
</style>
