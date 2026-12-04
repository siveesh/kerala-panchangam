# Changelog

## 2026-09-22 — Widget refresh investigation

- Phase 1: identified selected-day snapshot dependency and documented proposed independent daily widget architecture. Approval pending.
- Phase 2: evaluated rolling calculations versus cached snapshots and background timers; inspected local signing identities and installed signature. Recommendation ready; approval pending.
- Recorded evidence and session handoff. No production implementation or release yet.

## 2026-09-22 — Widget refresh repair installed

- User approved phases 1 and 2.
- Phase 3: widget computes seven daily entries independently; app shares configuration instead of a selected-day snapshot. Reused offline calculation and formatting sources; added explicit unavailable states and 24-hour formatting.
- Configured paid team signing and verified team-prefixed App Group access; removed the temporary filesystem exception.
- Phase 4: Debug/Release builds and signature verification passed; 5 widget tests passed; full suite reports 7 separate existing calendar/fixture failures. Installed provider logged successful timelines. Natural overnight rollover remains unobserved.
- Phase 5: updated architecture, feasibility, widget guide, evidence and handoff; added repeatable build/run entrypoint. Previous app archived before local installation.
