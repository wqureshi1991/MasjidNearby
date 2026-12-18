import Foundation
import Testing
@testable import MasjidNearby

@MainActor
struct HijriAdjustmentFormTests {
    private func makeViewModel() -> MasjidFormViewModel {
        MasjidFormViewModel(mode: .create(adminUID: "admin1"), repository: MockMasjidRepository(),
                            addressSearch: MockAddressSearchService(), onSaved: { _ in })
    }

    @Test func describesTheAdjustment() {
        let viewModel = makeViewModel()
        #expect(viewModel.hijriAdjustmentText == "None")
        viewModel.draft.hijriAdjustment = 1
        #expect(viewModel.hijriAdjustmentText == "+1 day")
        viewModel.draft.hijriAdjustment = -2
        #expect(viewModel.hijriAdjustmentText == "−2 days")
        #expect(viewModel.hijriPreview.contains("14"))
    }

    @Test func theDraftSavesAnAdjustmentOnlyWhenSet() {
        var draft = MasjidDraft(masjid: Fixtures.masjid())
        #expect(draft.makeMasjid(id: "m1", isVerified: false)?.hijriAdjustment == nil)
        draft.hijriAdjustment = -1
        let masjid = draft.makeMasjid(id: "m1", isVerified: false)
        #expect(masjid?.hijriAdjustment == -1)
        #expect(masjid.map { MasjidDraft(masjid: $0).hijriAdjustment } == -1)
    }
}
