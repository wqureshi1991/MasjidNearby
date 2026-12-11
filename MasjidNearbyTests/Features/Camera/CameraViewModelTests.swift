import Foundation
import Testing
@testable import MasjidNearby

@MainActor
struct CameraViewModelTests {
    @Test func startsLiveWhenAccessIsAllowed() async {
        let camera = MockCameraService(status: .authorized)
        let viewModel = CameraViewModel(mode: .timetable, camera: camera)

        await viewModel.start()

        #expect(viewModel.state == .live)
        #expect(await camera.isRunning)
        #expect(viewModel.guideText != nil)
    }

    @Test func asksForAccessTheFirstTime() async {
        let allowed = CameraViewModel(mode: .masjidPhoto, camera: MockCameraService(status: .notDetermined, grantsAccess: true))
        await allowed.start()
        #expect(allowed.state == .live)
        #expect(allowed.guideText == nil)

        let refused = CameraViewModel(mode: .masjidPhoto, camera: MockCameraService(status: .notDetermined, grantsAccess: false))
        await refused.start()
        #expect(refused.state == .denied)
    }

    @Test func explainsWhenThereIsNoCamera() async {
        let viewModel = CameraViewModel(mode: .timetable, camera: MockCameraService(isAvailable: false))
        await viewModel.start()
        #expect(viewModel.state == .unavailable)
    }

    @Test func takesRetakesAndUsesAPhoto() async {
        let photo = Data("timetable".utf8)
        let camera = MockCameraService(photo: .success(photo))
        let viewModel = CameraViewModel(mode: .timetable, camera: camera)
        let used = Recorder<Data>()
        viewModel.onUsePhoto = { used.record($0) }
        await viewModel.start()

        await viewModel.capture()
        #expect(viewModel.state == .captured(photo))

        viewModel.retake()
        #expect(viewModel.state == .live)

        await viewModel.capture()
        await viewModel.usePhoto()
        #expect(used.values == [photo])
        #expect(!(await camera.isRunning))
    }

    @Test func aFailedCaptureCanBeRetried() async {
        let viewModel = CameraViewModel(mode: .timetable,
                                        camera: MockCameraService(photo: .failure(.captureFailed("busy"))))
        await viewModel.start()

        await viewModel.capture()
        guard case .failed = viewModel.state else {
            Issue.record("Expected a failure")
            return
        }
        viewModel.retake()
        #expect(viewModel.state == .live)
    }

    @Test func cancellingStopsTheCamera() async {
        let camera = MockCameraService()
        let viewModel = CameraViewModel(mode: .masjidPhoto, camera: camera)
        var cancelled = false
        viewModel.onCancel = { cancelled = true }
        await viewModel.start()

        await viewModel.cancel()

        #expect(cancelled)
        #expect(!(await camera.isRunning))
    }

    @Test func aPhotoTakenForTheMasjidIsUploaded() async throws {
        let masjid = Fixtures.masjid()
        let repository = MockMasjidRepository(masjids: [masjid], adminUID: "admin1")
        let camera = MockCameraService(photo: .success(TestImages.png(width: 1200, height: 900)))
        let photos = MasjidPhotoViewModel(masjid: masjid, repository: repository,
                                          photoStore: LocalMasjidPhotoStore(directory: .temporaryDirectory.appending(path: UUID().uuidString)),
                                          camera: camera)
        var dismissed = false
        let cameraViewModel = photos.makeCameraViewModel(onDismiss: { dismissed = true })
        await cameraViewModel.start()
        await cameraViewModel.capture()

        await cameraViewModel.usePhoto()
        // The upload runs in its own task once the camera closes; wait for it.
        for _ in 0..<50 where photos.masjid.photoURL == nil {
            try await Task.sleep(for: .milliseconds(20))
        }

        #expect(dismissed)
        #expect(photos.masjid.photoURL != nil)
    }
}
