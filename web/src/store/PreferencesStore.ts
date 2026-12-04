// ─────────────────────────────────────────────────────────────────────────────
// PreferencesStore — localStorage-backed app preferences
// ─────────────────────────────────────────────────────────────────────────────

import type { AppPreferences } from '../models/CoreTypes'
import { DEFAULT_PREFERENCES } from '../models/CoreTypes'

const KEY = 'panchangam:prefs'
const MIGRATION_KEY = 'panchangam:migration:publishedCalendarDefault'

export function loadPreferences(): AppPreferences {
  try {
    const raw = localStorage.getItem(KEY)
    if (!raw) return { ...DEFAULT_PREFERENCES }
    const prefs: AppPreferences = { ...DEFAULT_PREFERENCES, ...JSON.parse(raw) }
    // One-time move off the old defaults, which put stars on the wrong day versus printed calendars.
    if (!localStorage.getItem(MIGRATION_KEY)) {
      localStorage.setItem(MIGRATION_KEY, '1')
      if (prefs.calculationMode === 'majorityCivilDay' || prefs.calculationMode === 'keralaTraditional') {
        prefs.calculationMode = 'publishedCalendar'
        savePreferences(prefs)
      }
    }
    return prefs
  } catch {
    return { ...DEFAULT_PREFERENCES }
  }
}

export function savePreferences(prefs: AppPreferences): void {
  localStorage.setItem(KEY, JSON.stringify(prefs))
}
