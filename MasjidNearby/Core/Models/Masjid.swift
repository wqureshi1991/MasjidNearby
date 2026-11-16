import Foundation

struct Masjid: Sendable, Hashable, Identifiable, Codable {
    let id: String
    let name: String
    let address: String
    let coordinates: Coordinates
    /// IANA identifier, e.g. "America/Los_Angeles". All of this masjid's times are in this zone.
    let timeZoneIdentifier: String
    let calculation: CalculationParameters
    /// Many masjids hold more than one Jumu'ah.
    let jumuah: [JumuahSlot]
    let isVerified: Bool
    /// A photo of the masjid, shown at the top of its page. Nil until the masjid adds one.
    var photoURL: URL? = nil

    var timeZone: TimeZone? {
        TimeZone(identifier: timeZoneIdentifier)
    }
}
