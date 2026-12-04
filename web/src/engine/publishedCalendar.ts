// Published (commercial) calendar overrides. Tables are generated into
// publishedCalendarData.ts by script/generate_published_calendars.py.
import { PUBLISHED_CALENDAR_TABLES } from './publishedCalendarData'
import type { NakshatraId } from '../models/MalayalamCalendar'

export interface PublishedCalendarTable {
  id: string
  source: string
  timeZone: string
  /** ISO date (yyyy-MM-dd) -> nakshatra index (0 = Ashwathi ... 26 = Revathi) */
  days: Record<string, number>
}

export interface PublishedNakshatra {
  nakshatra: NakshatraId
  source: string
}

export function publishedNakshatra(isoDate: string, timeZone: string): PublishedNakshatra | null {
  for (const table of PUBLISHED_CALENDAR_TABLES) {
    if (table.timeZone !== timeZone) continue
    const idx = table.days[isoDate]
    if (idx !== undefined) return { nakshatra: idx as NakshatraId, source: table.source }
  }
  return null
}
