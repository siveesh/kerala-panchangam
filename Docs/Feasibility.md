# Widget Refresh Feasibility

Date: 2026-09-22. Status: approved by the user on 2026-09-22; implemented.

## Findings

- DefaultPanchangamCalculator already provides asynchronous single-day offline calculations using Foundation. Reuse it in the widget with only its necessary dependencies. The five targeted tests, including multiple seven-day calculations, completed in approximately 0.022 seconds on this Mac. This is a test-process measurement, not a full WidgetKit memory/launch benchmark.
- More frequent reloads of WidgetDaySnapshot.json cannot fix the root cause because that file only changes while the main app runs.
- App-precomputed future snapshots are simpler but eventually expire if the app stays closed. Independent short rolling timelines avoid that dependency and year-end expiry.
- A persistent timer/background daemon adds unnecessary lifecycle and energy costs. WidgetKit timelines are the native solution.

## Signing evidence

Xcode 27.0 (27A266a) is installed. security find-identity reports valid Apple Development, Apple Distribution, and Developer ID Application identities. Both Xcode targets currently have empty DEVELOPMENT_TEAM values. The installed /Applications/Siveesh's Calendar.app is signed by the earlier Apple Development identity, TeamIdentifier 74LT6VCF2F, dated May 16. The installed widget includes the legacy group entitlement and temporary path exception. New keychain certificates do not change an already installed app. Determine the paid development certificate's actual team from certificate metadata rather than assuming the certificate common-name suffix is a team ID.

## Recommendation

Approve the design in Architecture.md: shared offline calculation with seven-day rolling WidgetKit timelines and properly verified signing/App Group access. Native frameworks introduce no new third-party dependency or licensing obligation. Existing approximate astronomy accuracy is unchanged. One app launch after upgrade may be needed to publish/migrate saved configuration; subsequent daily refreshes must work with the app closed.

## Primary references

- [Apple: Keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date): future entries and system-controlled reload budgets.
- [Apple: Configuring app groups](https://developer.apple.com/documentation/xcode/configuring-app-groups): shared app and extension access.
- [Apple: Accessing app group containers](https://developer.apple.com/documentation/xcode/accessing-app-group-containers): macOS team-prefixed groups and provisioning distinctions.

Read relevant local SK macOS corpus guidance on extensions, sandboxing, entitlements, and provisioning. WidgetKit-specific Apple guidance takes precedence over generic extension lifecycle descriptions.

## Resolved signing

Certificate metadata confirms paid team MURZTM33SD. Xcode registered this Mac for development and generated app/extension development profiles. Debug and Release builds are signed with that team. The old group failed an actual app write; the team-prefixed macOS group succeeded, and WidgetKit subsequently logged successful creation of seven entries. Installed build uses Apple Development signing for this Mac, not notarized Developer ID distribution.
