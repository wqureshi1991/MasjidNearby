import Foundation

/// A day in the Islamic (Hijri) calendar, using the Umm al-Qura calendar that Apple's
/// `Calendar` provides.
struct HijriDate: Sendable, Equatable {
    /// Months are 1 to 12: Muharram is 1, Ramadan 9, Dhu al-Hijjah 12.
    static let ramadan = 9
    /// The days a masjid may shift the date by, to match its own moon sighting.
    static let adjustmentRange = -2...2

    let year: Int
    let month: Int
    let day: Int
    /// Midday UTC on the matching Gregorian day, for formatting.
    private let gregorianDate: Date

    /// The Hijri date of `day`, shifted by `adjustment` days for a masjid that follows its
    /// own moon sighting.
    init(_ day: CalendarDay, adjustment: Int = 0) {
        let shifted = day.adding(days: Self.clampedAdjustment(adjustment))
        let date = shifted.startOfDayUTC.addingTimeInterval(12 * 3_600)
        let components = Self.calendar.dateComponents([.year, .month, .day], from: date)
        year = components.year ?? 0
        month = components.month ?? 0
        self.day = components.day ?? 0
        gregorianDate = date
    }

    var isRamadan: Bool { month == Self.ramadan }

    /// In the user's language and format, e.g. "Rajab 9, 1448 AH" in US English.
    func formatted(locale: Locale = .autoupdatingCurrent) -> String {
        let style = Date.FormatStyle(date: .long, time: .omitted, locale: locale,
                                     calendar: Self.calendar, timeZone: .gmt)
        return gregorianDate.formatted(style)
    }

    static func clampedAdjustment(_ adjustment: Int) -> Int {
        min(max(adjustment, adjustmentRange.lowerBound), adjustmentRange.upperBound)
    }

    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = .gmt
        return calendar
    }
}
