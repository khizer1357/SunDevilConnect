import Combine
import Foundation

@MainActor
final class CampusMapViewModel: ObservableObject {
    @Published private(set) var items: [MapPinItem] = []
    @Published var isLoading = false

    private let resolver: CampusLocationResolving

    init(resolver: CampusLocationResolving? = nil) {
        self.resolver = resolver ?? CampusLocationService()
    }

    func loadLocations(from descriptors: [LocationDescriptor]) async {
        isLoading = true

        var resolvedItems: [MapPinItem] = []
        for descriptor in descriptors {
            guard let location = await resolver.resolveCoordinate(for: descriptor.query) else { continue }

            resolvedItems.append(
                MapPinItem(
                    id: descriptor.id,
                    title: descriptor.title,
                    subtitle: descriptor.subtitle,
                    latitude: location.latitude,
                    longitude: location.longitude,
                    kind: descriptor.kind
                )
            )
        }

        items = resolvedItems
        isLoading = false
    }
}
