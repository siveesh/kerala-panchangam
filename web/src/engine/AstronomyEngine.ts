// ─────────────────────────────────────────────────────────────────────────────
// AstronomyEngine
// Ported from ApproximateAstronomyEngine.swift (74 lines)
// Provides Sun longitude, Moon longitude, ayanamsa, and solar day.
// ─────────────────────────────────────────────────────────────────────────────

import { toRad, toDeg, normalise, julianDay, julianCenturies } from '../utils/math'
import { tropicalGeocentricLongitude } from './PlanetaryCalculator'
import type { GeoLocation } from '../models/CoreTypes'

export interface SolarDay {
  sunrise: Date   // UTC Date
  sunset: Date    // UTC Date
}

// ---------------------------------------------------------------------------
// Ayanamsa (Lahiri / Chitrapaksha)
// Traditional Indian Lahiri value: 23.85675° at J2000.0; precession 50.290966"/year
// This matches N.C. Lahiri's 1956 definition used by Kerala panchangam software
// and prokerala.com. Do NOT use the Swiss Ephemeris IAU value (23.1898°) —
// that definition gives nakshatra dates 1 day off from traditional almanacs.
// ---------------------------------------------------------------------------
export function lahiriAyanamsa(date: Date): number {
  const jd = julianDay(date)
  const T = julianCenturies(jd)
  const years = T * 100
  return 23.85675 + (50.290966 / 3600) * years
}

// ---------------------------------------------------------------------------
// Tropical Sun longitude at a given UTC Date
// ---------------------------------------------------------------------------
export function tropicalSunLongitude(date: Date): number {
  return tropicalGeocentricLongitude('sun', julianDay(date))
}

// ---------------------------------------------------------------------------
// Tropical Moon longitude at a given UTC Date
// ---------------------------------------------------------------------------
export function tropicalMoonLongitude(date: Date): number {
  return tropicalGeocentricLongitude('moon', julianDay(date))
}

// ---------------------------------------------------------------------------
// Sidereal longitudes (subtract ayanamsa)
// ---------------------------------------------------------------------------
export function siderealSunLongitude(date: Date): number {
  return normalise(tropicalSunLongitude(date) - lahiriAyanamsa(date))
}

export function siderealMoonLongitude(date: Date): number {
  return normalise(tropicalMoonLongitude(date) - lahiriAyanamsa(date))
}

// ---------------------------------------------------------------------------
// Sunrise / Sunset
// USNO algorithm via hour angle of the Sun.
// Returns UTC Dates for sunrise and sunset on the calendar date containing
// the given UTC Date, at the given location.
// ---------------------------------------------------------------------------
export function solarDay(date: Date, location: GeoLocation): SolarDay {
  const jd = julianDay(date)
  const lat = toRad(location.latitude)
  const lon = location.longitude  // degrees

  const T  = julianCenturies(jd)
  // Mean longitude and mean anomaly of the Sun
  const L0 = normalise(280.46646 + 36000.76983 * T)
  const M  = toRad(normalise(357.52911 + 35999.05029 * T))
  // Equation of centre
  const C = (1.914602 - 0.004817*T) * Math.sin(M)
           + 0.019993 * Math.sin(2*M)
           + 0.000289 * Math.sin(3*M)
  const sunLon = toRad(normalise(L0 + C))

  // Obliquity of ecliptic (approximate)
  const eps = toRad(23.439 - 0.0000004 * T * 36525)

  // Sun declination
  const sinDec = Math.sin(eps) * Math.sin(sunLon)
  const dec = Math.asin(sinDec)

  // Hour angle for standard sunrise (solar depression h0 = -0.833°)
  // cosH = (sin(h0) - sin(lat)·sin(dec)) / (cos(lat)·cos(dec))
  // Must use Math.sin(h0), NOT Math.cos(h0) — sin(-0.833°)≈-0.01454 gives correct H≈90°
  const cosH = (Math.sin(toRad(-0.8333)) - Math.sin(lat) * sinDec)
             / (Math.cos(lat) * Math.cos(dec))
  // Clamp to avoid NaN at extreme latitudes
  const cosHClamped = Math.max(-1, Math.min(1, cosH))
  const H = toDeg(Math.acos(cosHClamped))  // degrees

  // Equation of time (minutes) — Meeus simplified
  const f = 279.575 + 0.9856 * (jd - 2451545)
  const fr = toRad(f)
  const EoT = -104 * Math.sin(fr) + 596 * Math.cos(fr)
            - 4 * Math.sin(2 * fr) - 12.79 * Math.cos(2 * fr) - 429 * Math.sin(fr - Math.PI/6)
  const EoTmin = EoT / 60

  // Local apparent noon offset from UTC noon
  const noonOffsetMin = -lon * 4 + EoTmin  // minutes from UTC noon

  // UTC times (minutes from UTC midnight of the UTC date containing `date`)
  const noonUTC = 720 + noonOffsetMin       // 720 = 12 * 60
  const sunriseUTC = noonUTC - H * 4
  const sunsetUTC  = noonUTC + H * 4

  // sunriseUTC / sunsetUTC are minutes from UTC midnight of the UTC day of `date`.
  // Zero out the time part of date to get UTC midnight, then add the offsets.
  const utcMidnight = new Date(date)
  utcMidnight.setUTCHours(0, 0, 0, 0)

  const sunrise = new Date(utcMidnight.getTime() + sunriseUTC * 60_000)
  const sunset  = new Date(utcMidnight.getTime() + sunsetUTC  * 60_000)

  return { sunrise, sunset }
}
