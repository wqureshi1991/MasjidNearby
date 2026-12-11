import Foundation

/// A camera that returns a canned photo. For tests and previews.
actor MockCameraService: CameraCapturing {
    private var status: CameraAuthorization
    private let grantsAccess: Bool
    private let available: Bool
    private let photo: Result<Data, CameraError>
    private(set) var isRunning = false

    init(status: CameraAuthorization = .authorized,
         grantsAccess: Bool = true,
         isAvailable: Bool = true,
         photo: Result<Data, CameraError> = .success(Data("photo".utf8))) {
        self.status = status
        self.grantsAccess = grantsAccess
        self.available = isAvailable
        self.photo = photo
    }

    func isAvailable() -> Bool {
        available
    }

    func authorization() -> CameraAuthorization {
        status
    }

    func requestAccess() -> Bool {
        if status == .notDetermined {
            status = grantsAccess ? .authorized : .denied
        }
        return status == .authorized
    }

    func start() throws -> AsyncStream<CameraFrame> {
        guard available else { throw CameraError.unavailable }
        isRunning = true
        return AsyncStream { $0.finish() }
    }

    func stop() {
        isRunning = false
    }

    func capturePhoto() throws -> Data {
        guard isRunning else { throw CameraError.notRunning }
        return try photo.get()
    }
}
