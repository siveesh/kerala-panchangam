# Yearly update against published calendars

The default calculation mode, **Published Calendar (Manorama)**, takes the nakshatra prevailing at
sunrise and then replaces it with the printed value on any day listed in
`Data/PublishedCalendars/*.json`. Days that are not listed use the sunrise calculation.

Why: the sunrise rule reproduced 282 of 287 transcribed Manorama days (Dec 2026 to Dec 2027). The
misses sit 5 to 48 minutes after sunrise, so a few days per year always need a manual correction.

## Each year
1. Transcribe the new calendar into `Data/PublishedCalendars/<source>-<year>.json`
   (copy `manorama-2027.json` for the format). Keys are ISO dates, values are nakshatra ids
   (`ashwathi` ... `revathi`, spellings in `script/generate_published_calendars.py`).
2. Regenerate the Swift and web tables:
   `python3 script/generate_published_calendars.py`
3. Check how far the pure calculation is from the printed calendar:
   `swift test --filter PublishedCalendarTests`. Add a similar check for the new year if needed.
   Look at the days where calculation and calendar differ; a gap of a few minutes after sunrise is
   normal, a large gap deserves a second look at the transcription.
4. Bump `cacheVersion` in `FilePanchangamCache.swift` so cached years are recomputed.
5. Commit the JSON and both generated files.

## Notes
- Overrides apply only to locations in the table's time zone (Asia/Kolkata).
- Switch to "Sunrise Nakshatra" in Settings to see the pure calculation.
- `Data/ValidationFixtures/thrissur-sample.json` has nakshatra values that disagree with the
  calendar (for example 2026-04-14), so do not use its stars as a reference. Its Rahu, Yamagandam
  and Gulika times follow the standard weekday table and are fine.

## Current coverage
- `manorama-2026.json`: 2026-01-01 to 2026-11-30 (January from the printed wall calendar; the Manorama app's January page was one day early).
- `manorama-2027.json`: 2026-12-01 to 2027-12-31.
- Pure sunrise rule vs published tables: 721 of 732 days agree.
