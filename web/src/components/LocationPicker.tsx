// ─────────────────────────────────────────────────────────────────────────────
// LocationPicker — searchable combobox for selecting a location
// Filters preset cities as you type; falls back to manual lat/lon entry.
// ─────────────────────────────────────────────────────────────────────────────

import { useState, useRef, useEffect } from 'react'
import type { GeoLocation } from '../models/CoreTypes'
import { KERALA_DISTRICTS, MAJOR_CITIES, INTERNATIONAL_CITIES } from '../models/CoreTypes'

const ALL_GROUPS = [
  { label: 'Kerala Districts', locs: KERALA_DISTRICTS },
  { label: 'Major Cities',     locs: MAJOR_CITIES     },
  { label: 'International',    locs: INTERNATIONAL_CITIES },
]

// Common IANA timezone options for custom entry
const TIMEZONE_OPTIONS = [
  { id: 'Asia/Kolkata',       label: 'Asia/Kolkata (IST, UTC+5:30)' },
  { id: 'Asia/Dubai',         label: 'Asia/Dubai (GST, UTC+4)' },
  { id: 'Asia/Singapore',     label: 'Asia/Singapore (SGT, UTC+8)' },
  { id: 'Asia/Kuala_Lumpur',  label: 'Asia/Kuala_Lumpur (MYT, UTC+8)' },
  { id: 'Asia/Colombo',       label: 'Asia/Colombo (SLST, UTC+5:30)' },
  { id: 'Asia/Bahrain',       label: 'Asia/Bahrain (AST, UTC+3)' },
  { id: 'Asia/Kuwait',        label: 'Asia/Kuwait (AST, UTC+3)' },
  { id: 'Asia/Riyadh',        label: 'Asia/Riyadh (AST, UTC+3)' },
  { id: 'Asia/Qatar',         label: 'Asia/Qatar (AST, UTC+3)' },
  { id: 'Asia/Muscat',        label: 'Asia/Muscat (GST, UTC+4)' },
  { id: 'Europe/London',      label: 'Europe/London (GMT/BST)' },
  { id: 'Europe/Paris',       label: 'Europe/Paris (CET/CEST, UTC+1/2)' },
  { id: 'America/New_York',   label: 'America/New_York (EST/EDT)' },
  { id: 'America/Toronto',    label: 'America/Toronto (EST/EDT)' },
  { id: 'America/Los_Angeles',label: 'America/Los_Angeles (PST/PDT)' },
  { id: 'America/Chicago',    label: 'America/Chicago (CST/CDT)' },
  { id: 'Australia/Sydney',   label: 'Australia/Sydney (AEDT)' },
  { id: 'Australia/Melbourne',label: 'Australia/Melbourne (AEDT)' },
  { id: 'Pacific/Auckland',   label: 'Pacific/Auckland (NZST)' },
  { id: 'UTC',                label: 'UTC' },
]

interface Props {
  value: GeoLocation
  onSelect: (loc: GeoLocation) => void
  /** Extra CSS classes on the outer wrapper */
  className?: string
  /** Compact mode: hide lat/lon/tz rows beneath the picker (shown in Settings only) */
  showCoords?: boolean
}

export function LocationPicker({ value, onSelect, className = '', showCoords = false }: Props) {
  const [query, setQuery] = useState(value.name)
  const [open, setOpen] = useState(false)
  const [showCustom, setShowCustom] = useState(false)
  const [customName, setCustomName] = useState('')
  const [customLat, setCustomLat]   = useState('')
  const [customLon, setCustomLon]   = useState('')
  const [customTz, setCustomTz]     = useState('Asia/Kolkata')
  const containerRef = useRef<HTMLDivElement>(null)

  // Keep display text in sync when parent changes value
  useEffect(() => { setQuery(value.name) }, [value.name])

  // Close on outside click / touch
  useEffect(() => {
    function onOutside(e: MouseEvent | TouchEvent) {
      if (containerRef.current && !containerRef.current.contains(e.target as Node)) {
        setOpen(false)
        setShowCustom(false)
        setQuery(value.name) // revert uncommitted text
      }
    }
    document.addEventListener('mousedown', onOutside)
    document.addEventListener('touchstart', onOutside)
    return () => {
      document.removeEventListener('mousedown', onOutside)
      document.removeEventListener('touchstart', onOutside)
    }
  }, [value.name])

  // Filter groups by query
  const q = query.toLowerCase()
  const filtered = ALL_GROUPS
    .map(g => ({ label: g.label, locs: g.locs.filter(l => l.name.toLowerCase().includes(q)) }))
    .filter(g => g.locs.length > 0)
  const hasResults = filtered.length > 0

  function pick(loc: GeoLocation) {
    onSelect(loc)
    setQuery(loc.name)
    setOpen(false)
    setShowCustom(false)
  }

  function applyCustom() {
    const lat = parseFloat(customLat)
    const lon = parseFloat(customLon)
    if (isNaN(lat) || isNaN(lon) || !customName.trim()) {
      alert('Please enter a name, latitude, and longitude.')
      return
    }
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
      alert('Latitude must be −90 to 90, longitude −180 to 180.')
      return
    }
    pick({ name: customName.trim(), latitude: lat, longitude: lon, timeZoneId: customTz })
    setCustomName(''); setCustomLat(''); setCustomLon(''); setCustomTz('Asia/Kolkata')
  }

  const inputCls = 'w-full text-sm text-stone-800 outline-none placeholder:text-stone-300 bg-transparent'

  return (
    <div ref={containerRef} className={`relative ${className}`}>
      {/* Search input */}
      <input
        type="text"
        value={query}
        placeholder="Type city or district…"
        className={inputCls}
        autoComplete="off"
        onChange={e => { setQuery(e.target.value); setOpen(true); setShowCustom(false) }}
        onFocus={() => setOpen(true)}
      />

      {/* Dropdown */}
      {open && (
        <div className="absolute left-0 right-0 top-full mt-1 bg-white border border-stone-200 rounded-xl shadow-xl z-[200] max-h-72 overflow-y-auto">

          {/* Preset results */}
          {filtered.map(g => (
            <div key={g.label}>
              <div className="sticky top-0 px-3 py-1 text-[10px] font-semibold uppercase tracking-wider text-stone-400 bg-stone-50 border-b border-stone-100">
                {g.label}
              </div>
              {g.locs.map(loc => (
                <button
                  key={loc.name}
                  className={`w-full text-left px-3 py-2 text-sm transition-colors
                    ${loc.name === value.name
                      ? 'bg-kerala-50 text-kerala-800 font-medium'
                      : 'text-stone-700 hover:bg-kerala-50 active:bg-kerala-100'}`}
                  onMouseDown={() => pick(loc)}
                  onTouchEnd={e => { e.preventDefault(); pick(loc) }}
                >
                  {loc.name}
                </button>
              ))}
            </div>
          ))}

          {/* No presets found — offer custom entry */}
          {!hasResults && !showCustom && (
            <div className="px-3 py-3">
              <p className="text-xs text-stone-400 mb-2">No preset cities match "<em>{query}</em>"</p>
              <button
                className="text-xs font-medium text-kerala-700 underline"
                onMouseDown={() => setShowCustom(true)}
                onTouchEnd={e => { e.preventDefault(); setShowCustom(true) }}
              >
                Enter coordinates manually →
              </button>
            </div>
          )}

          {/* Inline custom location form */}
          {showCustom && (
            <div className="px-3 py-3 space-y-2 border-t border-stone-100 bg-stone-50">
              <p className="text-xs font-semibold text-stone-600">Custom location</p>
              <input
                placeholder="City / place name"
                value={customName}
                onChange={e => setCustomName(e.target.value)}
                className="w-full text-sm border border-stone-200 rounded-lg px-2 py-1.5 bg-white outline-kerala-300"
              />
              <div className="flex gap-2">
                <input
                  placeholder="Latitude °N"
                  value={customLat}
                  type="number" step="0.0001" min="-90" max="90"
                  onChange={e => setCustomLat(e.target.value)}
                  className="flex-1 text-sm border border-stone-200 rounded-lg px-2 py-1.5 bg-white outline-kerala-300"
                />
                <input
                  placeholder="Longitude °E"
                  value={customLon}
                  type="number" step="0.0001" min="-180" max="180"
                  onChange={e => setCustomLon(e.target.value)}
                  className="flex-1 text-sm border border-stone-200 rounded-lg px-2 py-1.5 bg-white outline-kerala-300"
                />
              </div>
              <select
                value={customTz}
                onChange={e => setCustomTz(e.target.value)}
                className="w-full text-sm border border-stone-200 rounded-lg px-2 py-1.5 bg-white outline-kerala-300"
              >
                {TIMEZONE_OPTIONS.map(tz => (
                  <option key={tz.id} value={tz.id}>{tz.label}</option>
                ))}
              </select>
              <button
                onMouseDown={applyCustom}
                onTouchEnd={e => { e.preventDefault(); applyCustom() }}
                className="w-full py-2 rounded-lg bg-kerala-700 text-white text-sm font-semibold active:bg-kerala-800"
              >
                Use this location
              </button>
            </div>
          )}
        </div>
      )}

      {/* Optional coord/tz display beneath the field */}
      {showCoords && (
        <div className="mt-1 flex gap-3 text-[10px] text-stone-400">
          <span>{value.latitude.toFixed(4)}° N</span>
          <span>{value.longitude.toFixed(4)}° E</span>
          <span>{value.timeZoneId}</span>
        </div>
      )}
    </div>
  )
}
