# Malayalam Panchangam Day Widget

The small and medium widgets display today's date and panchangam for the location saved in the app. Browsing past or future dates in the app does not change the widget's day.

## Automatic updates

The app atomically publishes a versioned `PanchangamWidgetConfiguration.json` on launch and settings changes. The extension reads those settings and reuses the app's offline calculator and snapshot formatter to generate today plus six future days. Entries advance at civil midnight in the saved location's timezone. The provider requests a replacement timeline the following day; its future entries allow for delayed reloads. Each invocation calculates from the current date, even across year boundaries and while the main app is closed. macOS controls actual reload/presentation timing.

The widget uses the configured language and 12/24-hour time preference. Missing or unreadable configuration shows a setup message; calculation failures show an unavailable message and request a retry after 15 minutes. Gallery placeholders are never presented as real live data on failure.

## Signing and shared storage

Both Xcode targets use developer team `MURZTM33SD` and App Group `MURZTM33SD.com.malayalampanchangam.calendar`. Container access uses Foundation's App Group API. The temporary filesystem sandbox exception has been removed. This macOS team-prefixed group avoids depending on the old unprovisioned `group.` identifier.

On the first launch after upgrade, existing app preferences populate the new widget configuration. Old `WidgetDaySnapshot.json` data is preserved but no longer drives the widget. No family/profile data is copied into the widget group.

## Build and verify

- `./script/build_and_run.sh --verify`: signed Debug build, launch, process check. Requires the developer account in Xcode and this Mac registered for development.
- `swift test --filter WidgetTimelineTests`: focused boundary, configuration and failure tests.
- Release: `xcodebuild -project MalayalamPanchangamCalendar.xcodeproj -scheme "Siveesh's Calendar" -configuration Release -derivedDataPath .codex/widget-refresh/DerivedData -allowProvisioningUpdates build`.
- Unified logging: subsystem `com.malayalampanchangam.calendar`, category `Widget`; successful provider runs log `Created seven daily widget entries`.

Installed on this Mac at `/Applications/Siveesh's Calendar.app`. Open once after a fresh install to save settings, then it may be quit. If an old widget remains cached after an upgrade, remove and re-add Panchangam Day once. That should not be needed for daily refreshes.

See WidgetRefreshVerification.md for evidence, rollback details and outstanding overnight observation. The original repository DMG predates this repair and has not been replaced.
