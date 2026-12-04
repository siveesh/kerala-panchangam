import Foundation

// MARK: - Paksha
// Typed enum — Tithi.paksha currently returns String; this is the typed equivalent
// used by BirthDetails and DeathDetails. Bridge via Paksha.from(_:Tithi).

enum Paksha: String, CaseIterable, Codable, Identifiable, Sendable {
    case shukla
    case krishna

    var id: String { rawValue }

    var englishName: String {
        switch self {
        case .shukla:  "Shukla Paksha"
        case .krishna: "Krishna Paksha"
        }
    }

    var malayalamName: String {
        switch self {
        case .shukla:  "ശുക്ലപക്ഷം"
        case .krishna: "കൃഷ്ണപക്ഷം"
        }
    }

    var shortName: String {
        switch self {
        case .shukla:  "Shukla"
        case .krishna: "Krishna"
        }
    }

    /// Derives paksha from Tithi rawValue (0–14 = Shukla, 15–29 = Krishna).
    static func from(_ tithi: Tithi) -> Paksha {
        tithi.rawValue < 15 ? .shukla : .krishna
    }
}

