import Foundation

/// Shape of a `masjids/{id}` Firestore document. Pure Swift, so it is testable without Firebase.
///
/// Admin UIDs, verification and timestamps are written by the repository, not here:
/// they are not editable details.
enum MasjidDTO {
    enum Key {
        static let name = "name"
        static let address = "address"
        static let latitude = "latitude"
        static let longitude = "longitude"
        static let geohash = "geohash"
        static let timeZone = "timeZone"
        static let calculationMethod = "calculationMethod"
        static let asrMadhab = "asrMadhab"
        static let highLatitudeRule = "highLatitudeRule"
        static let jumuah = "jumuah"
        static let khutbah = "khutbah"
        static let iqamah = "iqamah"
        static let adminUIDs = "adminUIDs"
        static let verified = "verified"
        static let createdAt = "createdAt"
        static let updatedAt = "updatedAt"
        static let photoURL = "photoURL"
        static let hijriAdjustment = "hijriAdjustment"
    }

    /// The editable details of `masjid`.
    static func data(for masjid: Masjid) -> [String: Any] {
        var data: [String: Any] = [
            Key.name: masjid.name,
            Key.address: masjid.address,
            Key.latitude: masjid.coordinates.latitude,
            Key.longitude: masjid.coordinates.longitude,
            Key.geohash: Geohash.encode(masjid.coordinates),
            Key.timeZone: masjid.timeZoneIdentifier,
            Key.calculationMethod: masjid.calculation.method.rawValue,
            Key.asrMadhab: masjid.calculation.asrMadhab.rawValue,
            Key.highLatitudeRule: masjid.calculation.highLatitudeRule.rawValue,
            Key.jumuah: masjid.jumuah.map { slot -> [String: String] in
                var entry = [Key.khutbah: slot.khutbah.description]
                if let iqamah = slot.iqamah {
                    entry[Key.iqamah] = iqamah.description
                }
                return entry
            },
        ]
        // Always written, so setting it back to none replaces an earlier value.
        data[Key.hijriAdjustment] = masjid.hijriAdjustment ?? 0
        if let photoURL = masjid.photoURL {
            data[Key.photoURL] = photoURL.absoluteString
        }
        return data
    }

    static func masjid(id: String, data: [String: Any]) throws -> Masjid {
        guard let name = data[Key.name] as? String,
              let address = data[Key.address] as? String,
              let latitude = data[Key.latitude] as? Double,
              let longitude = data[Key.longitude] as? Double,
              let timeZone = data[Key.timeZone] as? String
        else { throw RepositoryError.invalidData("masjid \(id) is missing required fields") }

        let coordinates = Coordinates(latitude: latitude, longitude: longitude)
        guard coordinates.isValid else { throw RepositoryError.invalidData("masjid \(id) has invalid coordinates") }

        // Unknown or missing settings fall back to defaults rather than hiding the masjid.
        let method = (data[Key.calculationMethod] as? String).flatMap(CalculationMethod.init(rawValue:)) ?? .isna
        let madhab = (data[Key.asrMadhab] as? String).flatMap(AsrMadhab.init(rawValue:)) ?? .standard
        let rule = (data[Key.highLatitudeRule] as? String).flatMap(HighLatitudeRule.init(rawValue:)) ?? .middleOfNight

        let jumuahEntries = data[Key.jumuah] as? [[String: Any]] ?? []
        let jumuah = try jumuahEntries.map { entry -> JumuahSlot in
            guard let khutbah = (entry[Key.khutbah] as? String).flatMap({ WallClockTime($0) }) else {
                throw RepositoryError.invalidData("masjid \(id) has an invalid Jumu'ah time")
            }
            return JumuahSlot(khutbah: khutbah, iqamah: (entry[Key.iqamah] as? String).flatMap { WallClockTime($0) })
        }

        return Masjid(
            id: id,
            name: name,
            address: address,
            coordinates: coordinates,
            timeZoneIdentifier: timeZone,
            calculation: CalculationParameters(method: method, asrMadhab: madhab, highLatitudeRule: rule),
            jumuah: jumuah,
            isVerified: data[Key.verified] as? Bool ?? false,
            photoURL: (data[Key.photoURL] as? String).flatMap { URL(string: $0) },
            hijriAdjustment: (data[Key.hijriAdjustment] as? Int)
                .map { HijriDate.clampedAdjustment($0) }
                .flatMap { $0 == 0 ? nil : $0 }
        )
    }
}
