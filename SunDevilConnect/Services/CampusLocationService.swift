import Foundation
import MapKit

struct ResolvedLocation: Sendable {
    let latitude: Double
    let longitude: Double
}

protocol CampusLocationResolving {
    func resolveCoordinate(for query: String) async -> ResolvedLocation?
}

actor CampusLocationService: CampusLocationResolving {
    private var cache: [String: ResolvedLocation] = [:]

    func resolveCoordinate(for query: String) async -> ResolvedLocation? {
        if let cachedLocation = cache[query] {
            return cachedLocation
        }

        let primaryRequest = MKLocalSearch.Request()
        primaryRequest.naturalLanguageQuery = query
        primaryRequest.resultTypes = .pointOfInterest

        if let resolvedLocation = try? await search(with: primaryRequest) {
            cache[query] = resolvedLocation
            return resolvedLocation
        }

        let fallbackRequest = MKLocalSearch.Request()
        fallbackRequest.naturalLanguageQuery = query

        if let resolvedLocation = try? await search(with: fallbackRequest) {
            cache[query] = resolvedLocation
            return resolvedLocation
        }

        return nil
    }

    private func search(with request: MKLocalSearch.Request) async throws -> ResolvedLocation {
        let response = try await MKLocalSearch(request: request).start()
        let coordinate: CLLocationCoordinate2D?

        if #available(iOS 26.0, *) {
            coordinate = response.mapItems.first?.location.coordinate
        } else {
            coordinate = response.mapItems.first?.placemark.coordinate
        }

        guard let coordinate else {
            throw CampusLocationLookupError.noResults
        }

        return ResolvedLocation(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
    }
}

private enum CampusLocationLookupError: Error {
    case noResults
}
