import SwiftUI

/// One prayer in today's schedule: name, adhan and iqamah.
struct PrayerScheduleRow: View {
    let name: String
    let time: PrayerTime
    let viewModel: MasjidDetailViewModel
    let isNext: Bool
    /// Keeps the adhan and iqamah columns lined up across rows, growing with the text size.
    @ScaledMetric(relativeTo: .body) private var timeColumnWidth = 72.0

    var body: some View {
        AdaptiveStack {
            Text(name)
                .bold(isNext)
            Spacer()
            Text(viewModel.formatted(time.adhan))
                .monospacedDigit()
                .frame(minWidth: timeColumnWidth, alignment: .trailing)
            Text(time.iqamah.map { viewModel.formatted($0) } ?? "—")
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(minWidth: timeColumnWidth, alignment: .trailing)
        }
        .foregroundStyle(isNext ? Color.accentColor : Color.primary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(viewModel.scheduleRowAccessibilityLabel(name: name, time: time, isNext: isNext))
    }
}
