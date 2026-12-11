import Foundation

/// Single composition root. Coordinators receive this and hand
/// protocol-typed services to ViewModels.
struct AppDependencies: Sendable {
    let authService: any AuthService
    let masjidRepository: any MasjidRepository
    let addressSearch: any AddressSearchService
    let locationService: any LocationService
    let prayerTimeCalculator: any PrayerTimeCalculator
    let offlineStore: any OfflineStore
    let textRecognizer: any TextRecognizer
    let photoStore: any MasjidPhotoStore
    let camera: any CameraCapturing
    let notificationScheduler: any NotificationScheduler
    let alertSettingsStore: any PrayerAlertSettingsStore

    init(authService: any AuthService,
         masjidRepository: any MasjidRepository = MockMasjidRepository(),
         addressSearch: any AddressSearchService = MockAddressSearchService(),
         locationService: any LocationService = MockLocationService(),
         prayerTimeCalculator: any PrayerTimeCalculator = AstronomicalPrayerTimeCalculator(),
         offlineStore: any OfflineStore = InMemoryOfflineStore(),
         textRecognizer: any TextRecognizer = VisionTextRecognizer(),
         photoStore: any MasjidPhotoStore = LocalMasjidPhotoStore(),
         camera: any CameraCapturing = CameraService(),
         notificationScheduler: any NotificationScheduler = MockNotificationScheduler(),
         alertSettingsStore: any PrayerAlertSettingsStore = InMemoryPrayerAlertSettingsStore()) {
        self.authService = authService
        self.masjidRepository = masjidRepository
        self.addressSearch = addressSearch
        self.locationService = locationService
        self.prayerTimeCalculator = prayerTimeCalculator
        self.offlineStore = offlineStore
        self.textRecognizer = textRecognizer
        self.photoStore = photoStore
        self.camera = camera
        self.notificationScheduler = notificationScheduler
        self.alertSettingsStore = alertSettingsStore
    }

    @MainActor
    static func makeDefault(firebaseConfigured: Bool) -> AppDependencies {
        guard firebaseConfigured else {
            // No Firebase yet: in-memory sign-in and clearly-labelled sample masjids,
            // with real location and address search.
            return AppDependencies(
                authService: MockAuthService(),
                masjidRepository: DemoData.repository(),
                addressSearch: MapKitAddressSearchService(),
                locationService: CoreLocationService(),
                offlineStore: SwiftDataOfflineStore.makeDefault(),
                notificationScheduler: UserNotificationScheduler(),
                alertSettingsStore: UserDefaultsPrayerAlertSettingsStore()
            )
        }
        return AppDependencies(
            authService: LiveAuthService(backend: FirebaseAuthBackend(), profiles: FirestoreUserProfileStore()),
            masjidRepository: FirestoreMasjidRepository(),
            addressSearch: MapKitAddressSearchService(),
            locationService: CoreLocationService(),
            offlineStore: SwiftDataOfflineStore.makeDefault(),
            photoStore: FirebaseMasjidPhotoStore(),
            notificationScheduler: UserNotificationScheduler(),
            alertSettingsStore: UserDefaultsPrayerAlertSettingsStore()
        )
    }
}
