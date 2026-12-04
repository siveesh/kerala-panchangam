import XCTest
@testable import MalayalamPanchangamCalendar

final class WidgetTimelineTests: XCTestCase {
    private func config(_ location: GeoLocation = .thrissur) -> PanchangamWidgetConfiguration {
        PanchangamWidgetConfiguration(location: location, mode: .keralaTraditional, language: .english, uses24HourTime: true)
    }

    func testTimelineAdvancesAtLocationMidnightAcrossYearWithoutApp() async throws {
        let now = ISO8601DateFormatter().date(from: "2026-12-31T18:29:00Z")!
        let timeline = try await WidgetTimelineBuilder().build(configuration: config(), now: now)
        XCTAssertEqual(timeline.entries.count, 7)
        XCTAssertEqual(timeline.entries.first?.date, now)
        XCTAssertEqual(timeline.entries.first?.snapshot.gregorianDate, "31 Dec 2026")
        XCTAssertEqual(timeline.entries[1].snapshot.gregorianDate, "1 Jan 2027")
        XCTAssertEqual(timeline.entries[1].date.timeIntervalSince(now), 60, accuracy: 0.01)
        XCTAssertEqual(timeline.reloadAfter, timeline.entries[1].date)
        // Simulate a fresh provider invocation months later without republishing anything.
        let later = try await WidgetTimelineBuilder().build(configuration: config(), now: now.addingTimeInterval(90 * 86400))
        XCTAssertNotEqual(later.entries[0].snapshot.gregorianDate, timeline.entries[0].snapshot.gregorianDate)
    }

    func testLeapDayAndLanguageFormatting() async throws {
        let now = ISO8601DateFormatter().date(from: "2024-02-28T12:00:00Z")!
        let timeline = try await WidgetTimelineBuilder().build(configuration: config(), now: now)
        XCTAssertEqual(timeline.entries[1].snapshot.gregorianDate, "29 Feb 2024")
        XCTAssertEqual(timeline.entries[2].snapshot.gregorianDate, "1 Mar 2024")
        XCTAssertFalse(timeline.entries[0].snapshot.sunrise.contains("AM"))
        var translated = config()
        translated.language = .malayalam
        translated.uses24HourTime = false
        let other = try await WidgetTimelineBuilder().build(configuration: translated, now: now)
        XCTAssertNotEqual(other.entries[0].snapshot.malayalamMonth, timeline.entries[0].snapshot.malayalamMonth)
        XCTAssertTrue(other.entries[0].snapshot.sunrise.contains("AM"))
    }

    func testDSTUsesCalendarDaysRatherThan86400Seconds() async throws {
        let toronto = GeoLocation.internationalCities.first { $0.name == "Toronto" }!
        let now = ISO8601DateFormatter().date(from: "2026-03-07T12:00:00Z")!
        let timeline = try await WidgetTimelineBuilder().build(configuration: config(toronto), now: now)
        XCTAssertEqual(timeline.entries[2].date.timeIntervalSince(timeline.entries[1].date), 23 * 3600, accuracy: 0.01)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = toronto.timeZone
        for entry in timeline.entries.dropFirst() {
            XCTAssertEqual(calendar.component(.hour, from: entry.date), 0)
        }
    }

    func testConfigurationMissingCorruptVersionAndChangedSettings() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("configuration.json")
        let store = WidgetConfigurationStore(fileURL: url)
        XCTAssertThrowsError(try store.load())
        XCTAssertTrue(try store.save(config()))
        XCTAssertFalse(try store.save(config()))
        var changed = config()
        changed.location = GeoLocation.internationalCities.first { $0.name == "Doha" }!
        XCTAssertTrue(try store.save(changed))
        XCTAssertEqual(try store.load(), changed)
        changed.version = 999
        XCTAssertThrowsError(try store.save(changed))
        try Data("invalid json".utf8).write(to: url)
        XCTAssertThrowsError(try store.load())
    }

    func testCalculationFailurePropagatesForUnavailableState() async {
        let builder = WidgetTimelineBuilder(calculator: FailingWidgetCalculator())
        do {
            _ = try await builder.build(configuration: config())
            XCTFail("Expected failure")
        } catch { }
    }
}

private struct FailingWidgetCalculator: PanchangamCalculator {
    func calculateDay(date: Date, location: GeoLocation, mode: CalculationMode) async throws -> PanchangamDay {
        throw PanchangamError.invalidDate
    }
    func calculateYear(year: Int, location: GeoLocation, mode: CalculationMode) async throws -> [PanchangamDay] {
        throw PanchangamError.invalidDate
    }
}
