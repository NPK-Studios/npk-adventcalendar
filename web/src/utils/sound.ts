export interface SoundSettings {
  enabled: boolean
  volume: number
}

type Note = [frequency: number, start: number, duration?: number, gain?: number]

const E5 = 659.25
const G5 = 783.99
const C5 = 523.25
const D5 = 587.33

const tunes = {
  open: [
    [784, 0],
    [988, 0.08],
    [1175, 0.16],
    [1568, 0.24, 1.6],
  ],
  select: [
    [1319, 0, 0.5, 0.6],
    [1568, 0.06, 0.6, 0.6],
  ],
  locked: [[196, 0, 0.35, 0.7]],
  claim: [
    [E5, 0],
    [E5, 0.16],
    [E5, 0.32, 1],
    [E5, 0.64],
    [E5, 0.8],
    [E5, 0.96, 1],
    [E5, 1.28],
    [G5, 1.44],
    [C5, 1.6],
    [D5, 1.76],
    [E5, 1.92, 1.8],
  ],
} satisfies Record<string, Note[]>

export type Tune = keyof typeof tunes

let settings: SoundSettings = { enabled: true, volume: 0.35 }
let ctx: AudioContext | null = null

export function configureSounds(value?: SoundSettings) {
  if (value) settings = value
}

function bell(audio: AudioContext, [frequency, start, duration = 1.2, gain = 1]: Note) {
  const time = audio.currentTime + start
  const out = audio.createGain()
  out.gain.setValueAtTime(0.0001, time)
  out.gain.exponentialRampToValueAtTime(Math.max(0.0001, settings.volume * gain * 0.4), time + 0.01)
  out.gain.exponentialRampToValueAtTime(0.0001, time + duration)
  out.connect(audio.destination)

  for (const [ratio, amplitude] of [
    [1, 1],
    [2.76, 0.3],
    [5.4, 0.1],
  ] as const) {
    const osc = audio.createOscillator()
    const level = audio.createGain()
    osc.frequency.value = frequency * ratio
    level.gain.value = amplitude
    osc.connect(level).connect(out)
    osc.start(time)
    osc.stop(time + duration)
  }
}

export function play(tune: Tune) {
  if (!settings.enabled || settings.volume <= 0) return

  try {
    ctx ??= new AudioContext()
    void ctx.resume()
    for (const note of tunes[tune]) bell(ctx, note as Note)
  } catch {
    return
  }
}
