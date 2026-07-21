import Combine
import CoreLocation
import Foundation

@MainActor
final class InternshipsViewModel: ObservableObject {
    @Published private(set) var postings: [InternshipPosting] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedPosting: InternshipPosting?

    private let service: InternshipServiceProtocol

    init(service: InternshipServiceProtocol? = nil) {
        self.service = service ?? InternshipService()
    }

    func loadIfNeeded() async {
        guard postings.isEmpty else { return }

        isLoading = true
        errorMessage = nil

        do {
            postings = try await service.fetchInternships()
        } catch {
            postings = MockData.internships
            errorMessage = "Unable to reach the live internship feed right now. Showing local fallback listings instead."
        }

        isLoading = false
    }

    func toggleSaved(for posting: InternshipPosting) {
        guard let index = postings.firstIndex(where: { $0.id == posting.id }) else { return }
        postings[index].isSaved.toggle()
        selectedPosting = postings[index]
    }

    func isSaved(_ posting: InternshipPosting) -> Bool {
        postings.first(where: { $0.id == posting.id })?.isSaved ?? posting.isSaved
    }
}

@MainActor
final class EventsViewModel: ObservableObject {
    @Published private(set) var events = MockData.events
}

@MainActor
final class FoodSpotsViewModel: ObservableObject {
    @Published private(set) var foodSpots = MockData.foodSpots
}

@MainActor
final class LocationViewModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        authorizationStatus = locationManager.authorizationStatus
    }

    func requestWhenInUseAuthorization() {
        guard authorizationStatus == .notDetermined else { return }
        locationManager.requestWhenInUseAuthorization()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.authorizationStatus = manager.authorizationStatus
        }
    }

    var statusText: String {
        switch authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            return "Location enabled. The map can follow you around campus in real time. (Sometimes it doesnt Show ASU campus on Mac but i ran it on my iphone/iPad and it works flawlessly)"
        case .denied, .restricted:
            return "Location is off, but searchable campus places still appear on the map."
        case .notDetermined:
            return "Enable location so the map can follow your current position."
        @unknown default:
            return "Location status unavailable."
        }
    }
}
