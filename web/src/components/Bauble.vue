<script setup lang="ts">
defineProps<{
  value: number
}>()
</script>

<template>
  <svg class="bauble" viewBox="0 0 120 156" aria-hidden="true">
    <defs>
      <radialGradient id="bauble-glass" cx="0.38" cy="0.32" r="0.75">
        <stop offset="0" stop-color="#ff7d7d" />
        <stop offset="0.28" stop-color="#d9232f" />
        <stop offset="0.7" stop-color="#8c0c15" />
        <stop offset="1" stop-color="#3f0307" />
      </radialGradient>
      <radialGradient id="bauble-rim" cx="0.5" cy="0.5" r="0.5">
        <stop offset="0.78" stop-color="#ff9a9a" stop-opacity="0" />
        <stop offset="0.95" stop-color="#ffb3b3" stop-opacity="0.28" />
        <stop offset="1" stop-color="#ffb3b3" stop-opacity="0" />
      </radialGradient>
      <radialGradient id="bauble-shine" cx="0.5" cy="0.5" r="0.5">
        <stop offset="0" stop-color="#fff" stop-opacity="0.85" />
        <stop offset="1" stop-color="#fff" stop-opacity="0" />
      </radialGradient>
      <linearGradient id="bauble-gold" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stop-color="#fbe9b4" />
        <stop offset="0.45" stop-color="#d4a650" />
        <stop offset="1" stop-color="#7d571c" />
      </linearGradient>
      <linearGradient id="bauble-cap" x1="0" y1="0" x2="1" y2="0">
        <stop offset="0" stop-color="#6e4f1c" />
        <stop offset="0.3" stop-color="#f6e2a6" />
        <stop offset="0.55" stop-color="#a47c36" />
        <stop offset="0.8" stop-color="#f0d58a" />
        <stop offset="1" stop-color="#6e4f1c" />
      </linearGradient>
      <clipPath id="bauble-clip">
        <circle cx="60" cy="100" r="52" />
      </clipPath>
      <filter id="bauble-text" x="-20%" y="-20%" width="140%" height="140%">
        <feDropShadow dx="0" dy="1.5" stdDeviation="1.5" flood-color="#2a0205" flood-opacity="0.7" />
      </filter>
    </defs>

    <line x1="60" y1="0" x2="60" y2="22" stroke="#d4a650" stroke-width="1.6" />
    <circle cx="60" cy="27" r="5" fill="none" stroke="url(#bauble-gold)" stroke-width="2.4" />

    <circle cx="60" cy="100" r="52" fill="url(#bauble-glass)" />

    <g clip-path="url(#bauble-clip)">
      <path d="M0 122 Q60 136 120 122 L120 138 Q60 152 0 138 Z" fill="url(#bauble-gold)" />
      <path d="M0 126 Q60 140 120 126" fill="none" stroke="#7a0f15" stroke-width="1" opacity="0.55" />
      <path d="M0 134 Q60 148 120 134" fill="none" stroke="#7a0f15" stroke-width="1" opacity="0.55" />
      <path d="M0 64 Q60 76 120 64" fill="none" stroke="url(#bauble-gold)" stroke-width="2.2" />
      <circle cx="60" cy="100" r="52" fill="url(#bauble-rim)" />
    </g>

    <ellipse cx="38" cy="72" rx="15" ry="9" fill="url(#bauble-shine)" transform="rotate(-35 38 72)" />
    <circle cx="30" cy="86" r="2.4" fill="#fff" opacity="0.55" />

    <rect x="45" y="31" width="30" height="17" rx="3" fill="url(#bauble-cap)" />
    <path d="M50 33v13M55 33v13M60 33v13M65 33v13M70 33v13" stroke="#5c4115" stroke-width="0.8" opacity="0.45" />
    <rect x="43" y="45" width="34" height="5" rx="2" fill="url(#bauble-cap)" />

    <text
      x="60"
      y="113"
      text-anchor="middle"
      class="number"
      filter="url(#bauble-text)"
    >
      {{ value }}
    </text>
  </svg>
</template>

<style scoped>
.bauble {
  display: block;
  flex-shrink: 0;
  width: 7rem;
  margin-top: -1rem;
  filter: drop-shadow(0 0.9rem 1rem rgba(0, 0, 0, 0.45));
}

.number {
  fill: #fff4e0;
  font-family: 'Playfair Display', serif;
  font-size: 40px;
  font-weight: 900;
}
</style>
