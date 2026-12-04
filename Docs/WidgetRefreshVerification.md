# Widget Refresh Investigation Evidence

2026-09-22 — source and installed-signature inspection only.

- Provider getTimeline creates exactly one entry from loadSnapshot and requests another read six hours later.
- CalendarViewModel.publishSelectedDaySnapshot writes selectedDay and reloads WidgetKit only from the app.
- Both targets have empty DEVELOPMENT_TEAM build settings.
- Installed app signature: Apple Development, team 74LT6VCF2F, signed May 16, 2026. Widget entitlement includes temporary group-container path exception.
- Keychain reports seven identity entries including duplicates, with development, distribution and Developer ID identities. No private keys exported.
- Xcode 27.0 / 27A266a available.
- No build, tests, installation, runtime midnight observation, signing changes, or cleanup performed. Runtime App Group access failure has not been established; the refresh logic defect is established from source.
- Repository has extensive pre-existing working-tree modifications. Preserve them; do not reset or blanket-stage. No repository AGENTS.md or kickoff verification script exists in this established project; do not bootstrap over it.
- Default python3 shim is broken; system /usr/bin/python3 successfully ran SK retrieval.

## Implementation and QA — 2026-09-22

Approval received before production changes. Phases 3–5 completed for this local repair, with the limitations below.

- Debug: `./script/build_and_run.sh --verify` — BUILD SUCCEEDED, process launch confirmed.
- Release: signed xcodebuild — BUILD SUCCEEDED.
- Installed Release: `codesign --verify --deep --strict` passed. Both targets use MURZTM33SD; development certificate team verified from its OU.
- Shared configuration: actual app launch created valid version-1 JSON in the new team-prefixed group. The earlier old-group write failures were observed and resolved.
- Runtime: installed widget process logged `Created seven daily widget entries` twice at 16:33:00 local time. This verifies provider execution and shared configuration access.
- UI: signed app opened with existing location/preferences and calendar content. Selecting September 1 changed app selection but left shared configuration modification time unchanged (1790083903).
- Focused widget tests: 5/5 passed in approximately 0.022 seconds. Covered local midnight/year rollover, a later provider invocation with unchanged settings, leap day, DST, language/time formatting, configuration round trip/change/missing/corrupt/version errors, and calculation failure propagation.
- Full suite: 34 tests, 7 failures. Four calendar-period expectation failures and three fixture parsing failures (`vishakam`). These same seven failures appeared before the widget tests were added; their tests, fixtures, and calculation implementations have no content changes in this repair. Full suite is NOT green.
- Warning: existing unused `Om` in PlanetaryCalculator; no change made.
- App terminated after setup; process check returned no running app. No natural midnight rollover or subsequent scheduled provider invocation has yet been observed with the app closed. Desktop widget visual inspection could not be completed through the available UI surface.

## Installation / recovery / cleanup

- Installed build: `/Applications/Siveesh's Calendar.app`, Apple Development signed for this Mac. Not notarized and not claimed suitable for distribution to other Macs.
- Previous installed app archived at `.codex/widget-refresh/backup/PreviousCalendar.zip`; archive integrity checked successfully before replacement. Existing app preferences backed up to `Preferences.plist` in the same ignored local directory. No private keys exported.
- Personal storage and the old shared snapshot remain in place. New widget configuration is populated from existing preferences, avoiding a destructive container migration.
- Unregistered Debug/Release build-directory widget copies; `pluginkit` then reported only the installed extension. Build products, logs and rollback archive retained intentionally. No broad cleanup or reset of pre-existing working-tree file modes.
- Logs: `.codex/widget-refresh/build.log`, `release-build.log`, `widget-tests.log`, `tests-final.log`, `runtime.log`, `signature-check.log`.
