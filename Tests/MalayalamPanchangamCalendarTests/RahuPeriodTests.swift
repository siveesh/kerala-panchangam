import XCTest
@testable import MalayalamPanchangamCalendar

final class RahuPeriodTests: XCTestCase {
    private let tz = TimeZone(identifier: "Asia/Kolkata")!
    private let calculator = RahuPeriodCalculator()

    func testRahuPeriodsUseEightEqualDayParts() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = tz
        // 2026-01-05 is a Monday
        let date = try XCTUnwrap(calendar.date(from: DateComponents(timeZone: tz, year: 2026, month: 1, day: 5)))
        let sunrise = try XCTUnwrap(calendar.date(from: DateComponents(timeZone: tz, year: 2026, month: 1, day: 5, hour: 6)))
        let sunset = try XCTUnwrap(calendar.date(from: DateComponents(timeZone: tz, year: 2026, month: 1, day: 5, hour: 18)))

        let periods = calculator.periods(for: date, sunrise: sunrise, sunset: sunset, timeZone: tz)

        XCTAssertEqual(periods.rahu.end.timeIntervalSince(periods.rahu.start), 90 * 60, accuracy: 0.1)
        XCTAssertEqual(periods.yamagandam.end.timeIntervalSince(periods.yamagandam.start), 90 * 60, accuracy: 0.1)
        XCTAssertEqual(periods.gulika.end.timeIntervalSince(periods.gulika.start), 90 * 60, accuracy: 0.1)
    }

    // Traditional Kerala Panchangam weekday mappings (day part number, 1-8 from sunrise):
    //   Rahu:       Sun=8, Mon=2, Tue=7, Wed=5, Thu=6, Fri=4, Sat=3
    //   Yamagandam: Sun=5, Mon=4, Tue=3, Wed=2, Thu=1, Fri=7, Sat=6
    //   Gulika:     Sun=7, Mon=6, Tue=5, Wed=4, Thu=3, Fri=2, Sat=1
    // With a 6 AM-6 PM day (part = 90 min) Rahu is Sun 4:30 PM, Mon 7:30 AM, Tue 3 PM, Wed 12 PM,
    // Thu 1:30 PM, Fri 10:30 AM, Sat 9 AM, matching published Kerala almanacs.

    func testWeekdayPartMappingsMatchTraditionalTable() throws {
        let rahu       = [1: 8, 2: 2, 3: 7, 4: 5, 5: 6, 6: 4, 7: 3]
        let yamagandam = [1: 5, 2: 4, 3: 3, 4: 2, 5: 1, 6: 7, 7: 6]
        let gulika     = [1: 7, 2: 6, 3: 5, 4: 4, 5: 3, 6: 2, 7: 1]
        let partLength: TimeInterval = 90 * 60
        // 2026-01-04 is a Sunday (weekday 1) ... 2026-01-10 is a Saturday (weekday 7)
        for weekday in 1...7 {
            let day = 3 + weekday
            let date = try makeDate(year: 2026, month: 1, day: day, hour: 0)
            let sunrise = try makeDate(year: 2026, month: 1, day: day, hour: 6)
            let sunset = try makeDate(year: 2026, month: 1, day: day, hour: 18)
            let periods = calculator.periods(for: date, sunrise: sunrise, sunset: sunset, timeZone: tz)
            XCTAssertEqual(periods.rahu.start.timeIntervalSince(sunrise), Double(rahu[weekday]! - 1) * partLength, accuracy: 1, "Rahu weekday \(weekday)")
            XCTAssertEqual(periods.yamagandam.start.timeIntervalSince(sunrise), Double(yamagandam[weekday]! - 1) * partLength, accuracy: 1, "Yamagandam weekday \(weekday)")
            XCTAssertEqual(periods.gulika.start.timeIntervalSince(sunrise), Double(gulika[weekday]! - 1) * partLength, accuracy: 1, "Gulika weekday \(weekday)")
        }
    }

    func testRahuKalamMondayIsSecondDayPart() throws {
        // Monday: Rahu = part 2 → starts 90 min after sunrise (7:30 AM with standard day)
        let (date, sunrise, _) = try standardDay(weekday: 2, month: 1, day: 5, year: 2026)
        let sunset = try makeDate(year: 2026, month: 1, day: 5, hour: 18)
        let periods = calculator.periods(for: date, sunrise: sunrise, sunset: sunset, timeZone: tz)
        XCTAssertEqual(periods.rahu.start.timeIntervalSince(sunrise), 90 * 60, accuracy: 1)
    }

    func testRahuKalamSundayIsEighthDayPart() throws {
        // Sunday: Rahu = part 8 → starts at sunrise + 7 * (day/8)
        // 2026-01-04 is a Sunday
        let date = try makeDate(year: 2026, month: 1, day: 4, hour: 0)
        let sunrise = try makeDate(year: 2026, month: 1, day: 4, hour: 6)
        let sunset = try makeDate(year: 2026, month: 1, day: 4, hour: 18)
        let partLength: TimeInterval = 12 * 3600 / 8
        let expected = sunrise.addingTimeInterval(7 * partLength)
        let periods = calculator.periods(for: date, sunrise: sunrise, sunset: sunset, timeZone: tz)
        XCTAssertEqual(periods.rahu.start.timeIntervalSince(expected), 0, accuracy: 1)
    }

    func testYamagandamWednesdayIsSecondDayPart() throws {
        // Wednesday: Yamagandam = part 2 → starts 90 min after sunrise
        // 2026-01-07 is a Wednesday
        let date = try makeDate(year: 2026, month: 1, day: 7, hour: 0)
        let sunrise = try makeDate(year: 2026, month: 1, day: 7, hour: 6)
        let sunset = try makeDate(year: 2026, month: 1, day: 7, hour: 18)
        let periods = calculator.periods(for: date, sunrise: sunrise, sunset: sunset, timeZone: tz)
        XCTAssertEqual(periods.yamagandam.start.timeIntervalSince(sunrise), 90 * 60, accuracy: 1)
    }

    func testGulikaKalamFridayIsSecondDayPart() throws {
        // Friday: Gulika = part 2 → starts 90 min after sunrise
        // 2026-01-09 is a Friday
        let date = try makeDate(year: 2026, month: 1, day: 9, hour: 0)
        let sunrise = try makeDate(year: 2026, month: 1, day: 9, hour: 6)
        let sunset = try makeDate(year: 2026, month: 1, day: 9, hour: 18)
        let periods = calculator.periods(for: date, sunrise: sunrise, sunset: sunset, timeZone: tz)
        XCTAssertEqual(periods.gulika.start.timeIntervalSince(sunrise), 90 * 60, accuracy: 1)
    }

    // MARK: - Helpers

    private func makeDate(year: Int, month: Int, day: Int, hour: Int) throws -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        return try XCTUnwrap(cal.date(from: DateComponents(timeZone: tz, year: year, month: month, day: day, hour: hour)))
    }

    private func standardDay(weekday: Int, month: Int, day: Int, year: Int) throws -> (Date, Date, Date) {
        let date = try makeDate(year: year, month: month, day: day, hour: 0)
        let sunrise = try makeDate(year: year, month: month, day: day, hour: 6)
        let sunset = try makeDate(year: year, month: month, day: day, hour: 18)
        return (date, sunrise, sunset)
    }
}
