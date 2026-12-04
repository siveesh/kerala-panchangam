import Foundation

struct PanchangamWidgetConfiguration: Codable, Equatable, Sendable {
    var version = 1
    var location: GeoLocation
    var mode: CalculationMode
    var language: LanguagePreference
    var uses24HourTime: Bool

    func validate() throws {
        guard version == 1, TimeZone(identifier: location.timezoneIdentifier) != nil,
              location.latitude.isFinite, (-90...90).contains(location.latitude),
              location.longitude.isFinite, (-180...180).contains(location.longitude) else {
            throw CocoaError(.coderReadCorrupt)
        }
    }
}

struct WidgetConfigurationStore: Sendable {
    static let groupIdentifier = "MURZTM33SD.com.malayalampanchangam.calendar"
    private let fileURL: URL?

    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.groupIdentifier)?
            .appendingPathComponent("MalayalamPanchangamCalendar/PanchangamWidgetConfiguration.json")
    }

    func load() throws -> PanchangamWidgetConfiguration {
        guard let fileURL else { throw CocoaError(.fileReadNoPermission) }
        let configuration = try JSONDecoder().decode(PanchangamWidgetConfiguration.self, from: Data(contentsOf: fileURL))
        try configuration.validate()
        return configuration
    }

    /// Small synchronous atomic writes preserve the order of settings changes.
    @discardableResult
    func save(_ configuration: PanchangamWidgetConfiguration) throws -> Bool {
        try configuration.validate()
        guard let fileURL else { throw CocoaError(.fileWriteNoPermission) }
        if (try? load()) == configuration { return false }
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(configuration).write(to: fileURL, options: .atomic)
        return true
    }
}

struct WidgetDailyEntry: Sendable {
    let date: Date
    let snapshot: PanchangamDaySnapshot
}

struct WidgetDailyTimeline: Sendable {
    let entries: [WidgetDailyEntry]
    let reloadAfter: Date
}

struct WidgetTimelineBuilder: Sendable {
    var calculator: any PanchangamCalculator = DefaultPanchangamCalculator()

    func build(configuration: PanchangamWidgetConfiguration, now: Date = .now) async throws -> WidgetDailyTimeline {
        try configuration.validate()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = configuration.location.timeZone
        let start = calendar.startOfDay(for: now)
        var entries: [WidgetDailyEntry] = []
        for offset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else {
                throw PanchangamError.invalidDate
            }
            let day = try await calculator.calculateDay(date: date, location: configuration.location, mode: configuration.mode)
            entries.append(WidgetDailyEntry(date: offset == 0 ? now : date,
                snapshot: PanchangamDaySnapshot(day: day, languagePreference: configuration.language,
                                                uses24HourTime: configuration.uses24HourTime)))
        }
        // Ask tomorrow while retaining six future entries if the system delays the reload.
        return WidgetDailyTimeline(entries: entries, reloadAfter: entries[1].date)
    }
}
