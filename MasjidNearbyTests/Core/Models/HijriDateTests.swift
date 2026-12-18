import Foundation
import Testing
@testable import MasjidNearby

/// Expected dates come from an independent Umm al-Qura implementation (the hijridate library).
struct HijriDateTests {
    private func hijri(_ day: String, adjustment: Int = 0) -> HijriDate {
        HijriDate(Fixtures.day(day), adjustment: adjustment)
    }

    @Test(arguments: [
        ("2026-02-17", 1447, 8, 29),
        ("2026-02-18", 1447, 9, 1),
        ("2026-06-16", 1448, 1, 1),
        ("2026-12-18", 1448, 7, 9),
        ("2027-02-07", 1448, 8, 30),
        ("2027-02-08", 1448, 9, 1),
    ])
    func convertsToUmmAlQura(day: String, year: Int, month: Int, dayOfMonth: Int) {
        let date = hijri(day)
        #expect(date.year == year)
        #expect(date.month == month)
        #expect(date.day == dayOfMonth)
    }

    @Test func knowsWhenItIsRamadan() {
        #expect(!hijri("2027-02-07").isRamadan)
        #expect(hijri("2027-02-08").isRamadan)
    }

    @Test func aMasjidsAdjustmentShiftsTheDate() {
        // A masjid a day ahead of Umm al-Qura starts Ramadan on 7 February.
        #expect(hijri("2027-02-07", adjustment: 1).isRamadan)
        #expect(hijri("2027-02-07", adjustment: 1).day == 1)
        // A masjid a day behind is still in Sha'ban on 8 February.
        #expect(hijri("2027-02-08", adjustment: -1).month == 8)
        #expect(hijri("2027-02-08", adjustment: -1).day == 30)
    }

    @Test func adjustmentsAreLimitedToTwoDays() {
        #expect(HijriDate.clampedAdjustment(5) == 2)
        #expect(HijriDate.clampedAdjustment(-9) == -2)
        #expect(hijri("2027-02-08", adjustment: 7) == hijri("2027-02-08", adjustment: 2))
    }

    @Test func formatsInTheUsersLanguage() {
        let english = hijri("2027-02-08").formatted(locale: Locale(identifier: "en_US"))
        #expect(english.contains("Ramadan"))
        #expect(english.contains("1448"))
    }
}
