import type { SoundSettings } from './sound'

export interface UiTexts {
  advent: string
  calendar: string
  day: string
  dayUppercase: string
  today: string
  claimed: string
  clickGift: string
  back: string
  missed: string
  catchUp: string
  claim: string
  nextGift: string
  bonus: string
  bonusHint: string
}

export interface Gift {
  day: number
  label: string
  count: number
  claimed: boolean
}

export interface CalendarData {
  today: number
  progress: number
  gifts: Gift[]
  nextIn: number
  catchUp: { price: number } | false
  bonus: { claimed: boolean } | false
}

export interface TaskProgress {
  day: number
  label: string
  last: number
  value: number
  count: number
}

export interface OpenMessage {
  action: 'open'
  texts: UiTexts
  calendar: CalendarData
  sounds?: SoundSettings
}

export interface ProgressMessage {
  action: 'progress'
  texts: UiTexts
  timeout: number
  progress: TaskProgress
}

export type NuiMessage = OpenMessage | ProgressMessage
