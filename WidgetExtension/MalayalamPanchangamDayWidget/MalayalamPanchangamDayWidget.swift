import SwiftUI
import WidgetKit
import OSLog

// MARK: - Timeline Entry

struct MalayalamPanchangamDayEntry: TimelineEntry {
    let date: Date
    let snapshot: PanchangamDaySnapshot
    var message: String? = nil
}

struct MalayalamPanchangamDayProvider: TimelineProvider {
    func placeholder(in context: Context) -> MalayalamPanchangamDayEntry {
        MalayalamPanchangamDayEntry(date: .now, snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (MalayalamPanchangamDayEntry) -> Void) {
        if context.isPreview {
            completion(placeholder(in: context))
        } else {
            getTimeline(in: context) { timeline in completion(timeline.entries[0]) }
        }
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<MalayalamPanchangamDayEntry>) -> Void) {
        Task {
            let now = Date.now
            let configuration: PanchangamWidgetConfiguration
            do {
                configuration = try WidgetConfigurationStore().load()
            } catch {
                Logger(subsystem: "com.malayalampanchangam.calendar", category: "Widget").error("Widget configuration unavailable")
                completion(Timeline(entries: [MalayalamPanchangamDayEntry(date: now, snapshot: .placeholder,
                    message: "Open the app once to set up your widget.")], policy: .after(now.addingTimeInterval(900))))
                return
            }
            do {
                let result = try await WidgetTimelineBuilder().build(configuration: configuration, now: now)
                let entries = result.entries.map { MalayalamPanchangamDayEntry(date: $0.date, snapshot: $0.snapshot) }
                Logger(subsystem: "com.malayalampanchangam.calendar", category: "Widget").notice("Created seven daily widget entries")
                completion(Timeline(entries: entries, policy: .after(result.reloadAfter)))
            } catch {
                Logger(subsystem: "com.malayalampanchangam.calendar", category: "Widget").error("Widget calculation failed")
                completion(Timeline(entries: [MalayalamPanchangamDayEntry(date: now, snapshot: .placeholder,
                    message: "Panchangam unavailable. Will try again shortly.")], policy: .after(now.addingTimeInterval(900))))
            }
        }
    }
}

// MARK: - Small Widget View

private struct SmallWidgetView: View {
    let s: PanchangamDaySnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header row — weekday + icon
            HStack(alignment: .firstTextBaseline) {
                Text(s.weekday.prefix(3))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Image(systemName: "moon.stars.fill")
                    .font(.caption)
                    .foregroundStyle(.tint)
            }

            // Gregorian date large
            Text(s.gregorianDate)
                .font(.headline)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, 2)

            // Malayalam date
            Text("\(s.malayalamMonth)  \(s.malayalamDay)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.top, 1)

            Spacer(minLength: 4)
            Divider()
            Spacer(minLength: 4)

            // Nakshatra
            Label {
                Text(s.nakshatra)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            } icon: {
                Image(systemName: "sparkle")
            }
            .font(.caption2)

            // Rahu Kalam
            Label {
                Text(s.rahuKalam)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            } icon: {
                Image(systemName: "clock.badge.exclamationmark.fill")
            }
            .font(.caption2)
            .foregroundStyle(.orange)
            .padding(.top, 1)
        }
        .containerBackground(.background, for: .widget)
    }
}

// MARK: - Medium Widget View

private struct MediumWidgetView: View {
    let s: PanchangamDaySnapshot

    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            // LEFT — date block
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Image(systemName: "moon.stars.fill")
                        .font(.caption)
                        .foregroundStyle(.tint)
                    Text(s.weekday)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Text(s.gregorianDate)
                    .font(.title2.weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text("\(s.malayalamMonth)  \(s.malayalamDay)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                Text("KE \(s.kollavarshamYear)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)

                Spacer(minLength: 0)

                Text(s.locationName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Divider()

            // RIGHT — panchangam details
            VStack(alignment: .leading, spacing: 5) {
                detailRow(icon: "sparkle",
                          label: "Nakshatra",
                          value: s.nakshatra)

                detailRow(icon: "moon.circle.fill",
                          label: "Tithi",
                          value: s.tithi)

                detailRow(icon: "sunrise.fill",
                          label: "Sunrise",
                          value: s.sunrise)

                detailRow(icon: "clock.badge.exclamationmark.fill",
                          label: "Rahu",
                          value: s.rahuKalam,
                          valueColor: .orange)
            }
        }
        .padding(.horizontal, 4)
        .containerBackground(.background, for: .widget)
    }

    @ViewBuilder
    private func detailRow(
        icon: String,
        label: String,
        value: String,
        valueColor: Color = .primary
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.tint)
                .frame(width: 14)
            VStack(alignment: .leading, spacing: 0) {
                Text(label)
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Text(value)
                    .font(.caption)
                    .foregroundStyle(valueColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
    }
}

// MARK: - Entry View (dispatches to size-specific views)

struct MalayalamPanchangamDayWidgetView: View {
    let entry: MalayalamPanchangamDayEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if let message = entry.message {
            VStack(alignment: .leading, spacing: 8) {
                Label("Panchangam", systemImage: "moon.stars.fill").font(.headline)
                Text(message).font(.caption)
            }
            .containerBackground(.background, for: .widget)
        } else {
        switch family {
        case .systemMedium:
            MediumWidgetView(s: entry.snapshot)
        default:
            SmallWidgetView(s: entry.snapshot)
        }
        }
    }
}

// MARK: - Widget Declaration

struct MalayalamPanchangamDayWidget: Widget {
    let kind = "MalayalamPanchangamDayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MalayalamPanchangamDayProvider()) { entry in
            MalayalamPanchangamDayWidgetView(entry: entry)
        }
        .configurationDisplayName("Panchangam Day")
        .description("Gregorian and Malayalam date, nakshatra, tithi, sunrise, and Rahu Kalam.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Widget Bundle

@main
struct MalayalamPanchangamWidgetBundle: WidgetBundle {
    var body: some Widget {
        MalayalamPanchangamDayWidget()
    }
}
