import Foundation

/// In-memory masjids and schedules. Used by tests, and by the app when Firebase isn't configured.
actor MockMasjidRepository: MasjidRepository {
    private var masjids: [String: Masjid] = [:]
    private var admins: [String: String] = [:]   // masjid ID → admin UID
    private var schedules: [String: [CalendarDay: DailyPrayerTimes]] = [:]
    private var nextError: RepositoryError?
    private(set) var publishCallCount = 0

    init(masjids: [Masjid] = [], adminUID: String? = nil, published: [String: [DailyPrayerTimes]] = [:]) {
        for masjid in masjids {
            self.masjids[masjid.id] = masjid
            if let adminUID {
                admins[masjid.id] = adminUID
            }
        }
        for (masjidID, days) in published {
            schedules[masjidID] = Dictionary(days.map { ($0.day, $0) }, uniquingKeysWith: { _, latest in latest })
        }
    }

    func masjid(administeredBy adminUID: String) throws -> Masjid? {
        try throwInjectedError()
        guard let id = admins.first(where: { $0.value == adminUID })?.key else { return nil }
        return masjids[id]
    }

    func createMasjid(from draft: MasjidDraft, adminUID: String) throws -> Masjid {
        try throwInjectedError()
        guard let masjid = draft.makeMasjid(id: "masjid-\(masjids.count + 1)", isVerified: false) else {
            throw RepositoryError.invalidData("the masjid details are incomplete")
        }
        masjids[masjid.id] = masjid
        admins[masjid.id] = adminUID
        return masjid
    }

    func updateMasjid(_ masjid: Masjid, with draft: MasjidDraft) throws -> Masjid {
        try throwInjectedError()
        guard masjids[masjid.id] != nil else { throw RepositoryError.notFound }
        guard var updated = draft.makeMasjid(id: masjid.id, isVerified: masjid.isVerified) else {
            throw RepositoryError.invalidData("the masjid details are incomplete")
        }
        // The form doesn't edit the photo, so keep the one the masjid has.
        updated.photoURL = masjid.photoURL
        masjids[masjid.id] = updated
        return updated
    }

    func setPhotoURL(_ url: URL?, masjidID: String) throws {
        try throwInjectedError()
        guard masjids[masjidID] != nil else { throw RepositoryError.notFound }
        masjids[masjidID]?.photoURL = url
    }

    func verifiedMasjids(near center: Coordinates, radiusMeters: Double) throws -> [Masjid] {
        try throwInjectedError()
        return masjids.values
            .filter { $0.isVerified && $0.coordinates.distance(to: center) <= radiusMeters }
            .sorted { $0.coordinates.distance(to: center) < $1.coordinates.distance(to: center) }
    }

    func schedule(masjidID: String, from start: CalendarDay, through end: CalendarDay) throws -> [DailyPrayerTimes] {
        try throwInjectedError()
        return (schedules[masjidID] ?? [:]).values
            .filter { $0.day >= start && $0.day <= end }
            .sorted { $0.day < $1.day }
    }

    func publish(_ days: [DailyPrayerTimes], masjidID: String) throws {
        try throwInjectedError()
        publishCallCount += 1
        var schedule = schedules[masjidID] ?? [:]
        let now = Date()
        for day in days {
            var stamped = day
            stamped.updatedAt = now
            schedule[day.day] = stamped
        }
        schedules[masjidID] = schedule
    }

    // MARK: - Test hooks

    func failNextCall(with error: RepositoryError) {
        nextError = error
    }

    func storedMasjid(id: String) -> Masjid? {
        masjids[id]
    }

    private func throwInjectedError() throws {
        guard let error = nextError else { return }
        nextError = nil
        throw error
    }
}
