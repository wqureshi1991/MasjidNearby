import Foundation
import Testing
@testable import MasjidNearby

/// Display decisions the masjid page's views read from its ViewModel.
@MainActor
struct MasjidDetailPresentationTests {
    private let viewModel = MasjidDetailViewModel(
        masjid: Fixtures.masjid(isVerified: true),
        distanceMeters: nil,
        repository: MockMasjidRepository(),
        calculator: MockPrayerTimeCalculator(result: .success(Fixtures.times(on: "2026-10-21")))
    )

    @Test func onlyTodaysNextPrayerIsHighlighted() {
        let dhuhr = UpcomingPrayer(prayer: .dhuhr, adhan: Date(), iqamah: nil, isTomorrow: false)
        let tomorrowsFajr = UpcomingPrayer(prayer: .fajr, adhan: Date(), iqamah: nil, isTomorrow: true)

        #expect(viewModel.isNext(.dhuhr, upcoming: dhuhr))
        #expect(!viewModel.isNext(.asr, upcoming: dhuhr))
        #expect(!viewModel.isNext(.fajr, upcoming: tomorrowsFajr))
        #expect(!viewModel.isNext(.fajr, upcoming: nil))
    }

    @Test func calculatedDaysExplainThemselves() {
        #expect(viewModel.todayFooter(for: Fixtures.times(on: "2026-10-21")).hasPrefix("This masjid hasn't published"))
        #expect(viewModel.todayFooter(for: Fixtures.times(on: "2026-10-21", source: .manual))
            == "Times are in America/Los_Angeles.")
    }

    @Test func scheduleRowsTellVoiceOverWhichTimeIsWhich() {
        let fajr = PrayerTime(adhan: Fixtures.time("05:53"), iqamah: Fixtures.time("06:15"))
        let label = viewModel.scheduleRowAccessibilityLabel(name: "Fajr", time: fajr, isNext: true)

        #expect(label.hasPrefix("Fajr, adhan "))
        #expect(label.contains(", iqamah "))
        #expect(label.hasSuffix(", next prayer"))

        let dhuhr = viewModel.scheduleRowAccessibilityLabel(name: "Dhuhr", time: PrayerTime(adhan: Fixtures.time("12:57")),
                                                            isNext: false)
        #expect(dhuhr.hasSuffix(", no iqamah time"))
    }

    @Test func showsTodaysGregorianAndHijriDates() {
        let viewModel = MasjidDetailViewModel(
            masjid: Fixtures.masjid(isVerified: true),
            distanceMeters: nil,
            repository: MockMasjidRepository(),
            calculator: MockPrayerTimeCalculator(result: .success(Fixtures.times(on: "2026-12-18"))),
            now: { Fixtures.day("2026-12-18").startOfDayUTC.addingTimeInterval(20 * 3_600) }
        )
        #expect(viewModel.todayDateText.contains(" · "))
        #expect(viewModel.todayDateText.contains("1448"))
    }
}
