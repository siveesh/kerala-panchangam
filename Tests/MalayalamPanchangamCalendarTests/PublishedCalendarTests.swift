import XCTest
@testable import MalayalamPanchangamCalendar

final class PublishedCalendarTests: XCTestCase {
    private func date(_ key: String) throws -> Date {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = GeoLocation.thrissur.timeZone
        return try XCTUnwrap(calendar.date(from: DateComponents(
            timeZone: calendar.timeZone, year: parts[0], month: parts[1], day: parts[2])))
    }

    func testDefaultModeIsPublishedCalendar() {
        XCTAssertEqual(AppPreferences.defaults.calculationMode, .publishedCalendar)
    }

    /// Regression: the Swift default used to put Thiruvonam on 9 Jan 2027; Manorama has it on 10 Jan.
    func testSunriseRuleMatchesManoramaJanuary2027() async throws {
        let calculator = DefaultPanchangamCalculator(publishedCalendars: NoPublishedCalendars())
        let expected: [(String, Nakshatra)] = [
            ("2027-01-09", .uthradam), ("2027-01-10", .thiruvonam), ("2027-01-11", .avittam)
        ]
        for (key, star) in expected {
            let day = try await calculator.calculateDay(date: try date(key), location: .thrissur, mode: .sunriseNakshatra)
            XCTAssertEqual(day.mainNakshatra, star, key)
        }
    }

    /// The pure sunrise calculation should reproduce almost all published days; the remaining
    /// few (about 1.5%) sit within minutes of a transition (Moon-model error). Guards against rule regressions.
    func testSunriseRuleAgreesWithPublishedTable() async throws {
        let calculator = DefaultPanchangamCalculator(publishedCalendars: NoPublishedCalendars())
        XCTAssertFalse(PublishedCalendarData.tables.isEmpty)
        var differing: [String] = []
        var total = 0
        for table in PublishedCalendarData.tables {
            for (key, raw) in table.days.sorted(by: { $0.key < $1.key }) {
                total += 1
                let day = try await calculator.calculateDay(date: try date(key), location: .thrissur, mode: .sunriseNakshatra)
                if day.mainNakshatra.rawValue != raw {
                    differing.append("\(key): printed \(Nakshatra(rawValue: raw)!.englishName), calculated \(day.mainNakshatra.englishName)")
                }
            }
        }
        print("PUBLISHED-DIFF \(differing.count)/\(total)\n" + differing.joined(separator: "\n"))
        XCTAssertLessThanOrEqual(differing.count, total / 25, "\(differing.count)/\(total) differ:\n" + differing.joined(separator: "\n"))
    }

    func testPublishedModeAppliesOverrideAndRecordsSource() async throws {
        let calculator = DefaultPanchangamCalculator()
        // 15 Nov 2027: calculation says Karthika at sunrise, Manorama prints Rohini.
        let day = try await calculator.calculateDay(date: try date("2027-11-15"), location: .thrissur, mode: .publishedCalendar)
        XCTAssertEqual(day.mainNakshatra, .rohini)
        XCTAssertNotNil(day.nakshatraOverrideSource)

        let calculated = try await calculator.calculateDay(date: try date("2027-11-15"), location: .thrissur, mode: .sunriseNakshatra)
        XCTAssertNil(calculated.nakshatraOverrideSource)
    }

    func testDaysNotInTableFallBackToCalculation() async throws {
        let calculator = DefaultPanchangamCalculator()
        let published = try await calculator.calculateDay(date: try date("2028-03-25"), location: .thrissur, mode: .publishedCalendar)
        let sunrise = try await calculator.calculateDay(date: try date("2028-03-25"), location: .thrissur, mode: .sunriseNakshatra)
        XCTAssertNil(published.nakshatraOverrideSource)
        XCTAssertEqual(published.mainNakshatra, sunrise.mainNakshatra)
    }
}
