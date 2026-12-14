import GoFlyCore
import MapKit

@MainActor
enum MapKitSearchRegionContext {
    static var current: MKCoordinateRegion?
}

@MainActor
final class MapKitPlaceSearch: PlaceSearching {
    /// Place search first; when nothing matches, retry without a leading postal code, then as
    /// a plain address geocode, which handles street addresses MKLocalSearch misses. If MapKit
    /// still has no such address (often a rural house number), fall back to an approximate area.
    func search(query: String) async throws -> [MapPlace] {
        try requireNetworkPath()
        do {
            let places = try await searchPlaces(query)
            if places.isEmpty { try requireNetworkPath() }
            return places
        } catch {
            try Task.checkCancellation()
            try requireNetworkPath()
            throw error
        }
    }

    private func requireNetworkPath() throws {
        if GoFlyPathMonitor.shared.observedStatus == .unsatisfied {
            throw PlaceSearchFailure.noInternetConnection
        }
    }

    private func searchPlaces(_ query: String) async throws -> [MapPlace] {
        let places = try await localSearch(query)
        if !places.isEmpty { return places }
        let stripped = AddressQuery.withoutPostalCode(query)
        if let stripped {
            let retried = try await localSearch(stripped)
            if !retried.isEmpty { return retried }
        }
        let geocoded = try await geocode(stripped ?? query)
        if !geocoded.isEmpty { return geocoded }
        return try await approximateSearch(query)
    }

    /// Geocodes looser forms (no country/postal code, then no house number), then the postal
    /// code alone; a place search runs only on the loosest form, since POI matches drift far.
    /// The single result keeps the typed text as title and is labelled approximate.
    private func approximateSearch(_ query: String) async throws -> [MapPlace] {
        let relaxed = AddressQuery.relaxed(query)
        var match: MapPlace?
        for address in relaxed.addresses where match == nil {
            match = try await geocode(address).first
        }
        if match == nil, let postalCode = relaxed.postalCode {
            match = try await geocode(postalCode).first
        }
        if match == nil, let loosest = relaxed.addresses.last {
            match = try await localSearch(loosest).first
        }
        guard let place = match else { return [] }
        return [MapPlace(id: place.id, title: query, coordinate: place.coordinate,
                         address: place.address ?? place.title, isApproximate: true)]
    }

    private func localSearch(_ query: String) async throws -> [MapPlace] {
        try Task.checkCancellation()
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        if let region = MapKitSearchRegionContext.current {
            request.region = region
        }
        let operation = MapKitSearchOperation(request: request)
        return try await withTaskCancellationHandler {
            let items = try await Self.treatingNotFoundAsEmpty { try await operation.start().mapItems }
            try Task.checkCancellation()
            return Self.mapPlaces(from: items)
        } onCancel: {
            Task { @MainActor in operation.cancel() }
        }
    }

    private func geocode(_ address: String) async throws -> [MapPlace] {
        try Task.checkCancellation()
        guard let request = MKGeocodingRequest(addressString: address) else { return [] }
        if let region = MapKitSearchRegionContext.current {
            request.region = region
        }
        let operation = MapKitGeocodeOperation(request: request)
        return try await withTaskCancellationHandler {
            let items = try await Self.treatingNotFoundAsEmpty { try await operation.items() }
            try Task.checkCancellation()
            return Self.mapPlaces(from: items)
        } onCancel: {
            Task { @MainActor in operation.cancel() }
        }
    }

    private static func treatingNotFoundAsEmpty(
        _ body: () async throws -> [MKMapItem]
    ) async throws -> [MKMapItem] {
        do {
            return try await body()
        } catch let error as MKError where error.code == .placemarkNotFound {
            return []
        }
    }

    private static func mapPlaces(from items: [MKMapItem]) -> [MapPlace] {
        var seen: Set<PlaceIdentity> = []
        return items.compactMap { item in
            guard let coordinate = GeoCoordinate(
                latitude: item.location.coordinate.latitude,
                longitude: item.location.coordinate.longitude
            ) else { return nil }
            let identity = item.identifier.map { PlaceIdentity.mapKit($0.rawValue) }
                ?? .coordinate(coordinate)
            guard seen.insert(identity).inserted else { return nil }
            let address = item.address?.fullAddress.trimmingCharacters(in: .whitespacesAndNewlines)
            let title = item.goFlyPlaceTitle(fallbackCoordinate: coordinate)
            return MapPlace(id: identity, title: title, coordinate: coordinate, address: address)
        }
    }
}

/// Keeps the non-Sendable MapKit request on one actor, including cancellation.
@MainActor
private final class MapKitSearchOperation {
    private let search: MKLocalSearch
    init(request: MKLocalSearch.Request) { search = MKLocalSearch(request: request) }
    func start() async throws -> MKLocalSearch.Response { try await search.start() }
    func cancel() { search.cancel() }
}

@MainActor
private final class MapKitGeocodeOperation {
    private let request: MKGeocodingRequest
    init(request: MKGeocodingRequest) { self.request = request }
    func items() async throws -> [MKMapItem] { try await request.mapItems }
    func cancel() { request.cancel() }
}
