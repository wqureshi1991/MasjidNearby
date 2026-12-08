import Foundation
import Testing
@testable import MasjidNearby

@MainActor
struct MasjidPhotoViewModelTests {
    private struct Setup {
        let viewModel: MasjidPhotoViewModel
        let repository: MockMasjidRepository
        let store: LocalMasjidPhotoStore
        let saved: Recorder<Masjid>
    }

    private func makeSetup(masjid: Masjid = Fixtures.masjid()) -> Setup {
        let repository = MockMasjidRepository(masjids: [masjid], adminUID: "admin1")
        let store = LocalMasjidPhotoStore(directory: .temporaryDirectory.appending(path: UUID().uuidString))
        let viewModel = MasjidPhotoViewModel(masjid: masjid, repository: repository, photoStore: store)
        let saved = Recorder<Masjid>()
        viewModel.onSaved = { saved.record($0) }
        return Setup(viewModel: viewModel, repository: repository, store: store, saved: saved)
    }

    @Test func uploadingSavesAShrunkPhotoOnTheMasjid() async throws {
        let setup = makeSetup()

        await setup.viewModel.upload(imageData: TestImages.png(width: 3200, height: 1800))

        #expect(setup.viewModel.state.isLoaded)
        let url = try #require(setup.viewModel.masjid.photoURL)
        #expect(try await setup.repository.masjid(administeredBy: "admin1")?.photoURL == url)
        #expect(setup.saved.values.last?.photoURL == url)
        let stored = try #require(await setup.store.photoData(masjidID: "m1"))
        #expect(TestImages.info(of: stored)?.width == PhotoCompressor.maxPixelSize)
    }

    @Test func removingClearsThePhoto() async throws {
        let setup = makeSetup()
        await setup.viewModel.upload(imageData: TestImages.png(width: 800, height: 450))

        await setup.viewModel.removePhoto()

        #expect(setup.viewModel.masjid.photoURL == nil)
        #expect(try await setup.repository.masjid(administeredBy: "admin1")?.photoURL == nil)
        #expect(await setup.store.photoData(masjidID: "m1") == nil)
        #expect(setup.viewModel.statusText == "Photo removed.")
    }

    @Test func anUnreadablePhotoChangesNothing() async throws {
        let setup = makeSetup()

        await setup.viewModel.upload(imageData: Data("not an image".utf8))

        #expect(setup.viewModel.state.error is MasjidPhotoError)
        #expect(setup.viewModel.masjid.photoURL == nil)
        #expect(setup.saved.values.isEmpty)
    }

    @Test func aFailedSaveIsShownAndNothingChanges() async throws {
        let setup = makeSetup()
        await setup.repository.failNextCall(with: .network)

        await setup.viewModel.upload(imageData: TestImages.png(width: 800, height: 450))

        #expect(setup.viewModel.state.error != nil)
        #expect(setup.viewModel.masjid.photoURL == nil)
        #expect(setup.saved.values.isEmpty)
    }

    @Test func theButtonSaysAddOrReplace() async {
        let setup = makeSetup()
        #expect(setup.viewModel.pickerTitle == "Choose Photo")
        await setup.viewModel.upload(imageData: TestImages.png(width: 800, height: 450))
        #expect(setup.viewModel.pickerTitle == "Replace Photo")
    }
}
