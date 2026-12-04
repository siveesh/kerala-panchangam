import Foundation

/// A printed/commercial calendar's nakshatra for each listed civil day.
/// Days that were not transcribed are simply absent and fall back to calculation.
struct PublishedCalendarTable: Sendable {
    let id: String
    let source: String
    let timeZoneIdentifier: String
    /// ISO date (yyyy-MM-dd) -> `Nakshatra.rawValue`.
    let days: [String: Int]
}

struct PublishedNakshatra: Sendable, Equatable {
    let nakshatra: Nakshatra
    let source: String
}

protocol PublishedNakshatraProviding: Sendable {
    func nakshatra(isoDateKey: String, timeZone: TimeZone) -> PublishedNakshatra?
}

/// Looks days up in the tables generated into `PublishedCalendarData`.
/// Applies only to the time zone a table was published for (Kerala: Asia/Kolkata).
struct BundledPublishedCalendars: PublishedNakshatraProviding {
    private let tables: [PublishedCalendarTable]

    init(tables: [PublishedCalendarTable] = PublishedCalendarData.tables) {
        self.tables = tables
    }

    func nakshatra(isoDateKey: String, timeZone: TimeZone) -> PublishedNakshatra? {
        for table in tables where table.timeZoneIdentifier == timeZone.identifier {
            if let raw = table.days[isoDateKey], let star = Nakshatra(rawValue: raw) {
                return PublishedNakshatra(nakshatra: star, source: table.source)
            }
        }
        return nil
    }
}

struct NoPublishedCalendars: PublishedNakshatraProviding {
    func nakshatra(isoDateKey: String, timeZone: TimeZone) -> PublishedNakshatra? { nil }
}
