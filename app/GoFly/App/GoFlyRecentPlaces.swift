import Combine
import Foundation
import GoFlyCore

@MainActor
final class GoFlyRecentPlaces: ObservableObject {
    struct ResolvedPlace: Codable {
        let title: String
        let area: String?
        let localeIdentifier: String?
    }

    struct Selection {
        let place: MapPlace
        let selectedAt: Date?
        let resolvedPlace: ResolvedPlace?

        func resolvedPlace(for locale: String) -> ResolvedPlace? {
            if let identifier = resolvedPlace?.localeIdentifier, identifier != locale { return nil }
            return resolvedPlace
        }
    }

    typealias Resolve = @MainActor (GeoCoordinate) async throws -> ResolvedPlace?
    private static let limit = 8
    private let file: AtomicFile?
    private let resolve: Resolve?
    private var needsLoad = true
    @Published private(set) var selections: [Selection] = []
    var places: [MapPlace] { selections.map(\.place) }

    init(supportDirectory: URL?, resolve: Resolve? = nil) {
        self.resolve = resolve
        file = supportDirectory.map {
            AtomicFile(directory: $0.appendingPathComponent("RecentPlaces", isDirectory: true),
                       filename: "places.json", maximumBytes: 256 * 1024)
        }
        loadIfNeeded()
    }

    private func loadIfNeeded() {
        guard needsLoad else { return }
        do {
            let saved = try file?.loadJSON([Entry].self) ?? []
            selections = saved.prefix(Self.limit).compactMap(\.selection)
            needsLoad = false
        } catch is DecodingError {
            // An unreadable archive can be replaced by the next selection.
            needsLoad = false
            Diagnostics.shared.record("search.recentLoadFailed", category: .device, level: .error)
        } catch {
            // Retry before recording so a transient read error cannot erase history.
            Diagnostics.shared.record("search.recentLoadFailed", category: .device, level: .error)
        }
    }

    func record(_ place: MapPlace) {
        loadIfNeeded()
        guard !needsLoad else { return }
        let previous = selections.first { $0.place.coordinate == place.coordinate }
        var resolvedPlace = previous?.resolvedPlace
        if Self.readableName(for: place) == nil, let previous, let title = Self.readableName(for: previous.place) {
            resolvedPlace = ResolvedPlace(title: title, area: Self.readableText(previous.place.address),
                                          localeIdentifier: nil)
        }
        let latest = Selection(place: place, selectedAt: .now, resolvedPlace: resolvedPlace)
        let updated = [latest] + selections.filter { $0.place.coordinate != place.coordinate }
        replace(with: Array(updated.prefix(Self.limit)))
    }

    func clear() {
        replace(with: [])
    }

    /// An open history list can fill in local names while its existing rows remain usable.
    func enrich(_ coordinates: [GeoCoordinate], locale: String) async {
        guard let resolve else { return }
        for coordinate in coordinates {
            guard !Task.isCancelled else { return }
            guard let selection = selections.first(where: { $0.place.coordinate == coordinate }),
                  selection.resolvedPlace(for: locale) == nil,
                  Self.readableName(for: selection.place) == nil else { continue }
            do {
                if let result = try await resolve(coordinate), !Task.isCancelled,
                   let index = selections.firstIndex(where: { $0.place.coordinate == coordinate }),
                   selections[index].selectedAt == selection.selectedAt {
                    var updated = selections
                    updated[index] = Selection(place: selection.place, selectedAt: selection.selectedAt,
                                               resolvedPlace: ResolvedPlace(title: result.title, area: result.area,
                                                                            localeIdentifier: locale))
                    replace(with: updated)
                }
                try await Task.sleep(for: .milliseconds(300))
            } catch {
                // Leave unresolved entries available and try again the next time history opens.
                return
            }
        }
    }

    static func readableText(_ value: String?) -> String? {
        guard let trimmed = value?.split(whereSeparator: \.isNewline).joined(separator: ", ")
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else { return nil }
        if case .coordinate = CoordinateTextParser.parse(trimmed) { return nil }
        return trimmed
    }

    static func readableName(for place: MapPlace) -> String? {
        readableText(FavoriteLabelDefaults.defaultName(for: place))
    }

    private func replace(with updated: [Selection]) {
        do {
            try file?.saveJSON(updated.map(Entry.init))
            needsLoad = false
            selections = updated
        } catch {
            Diagnostics.shared.record("search.recentSaveFailed", category: .device, level: .error)
        }
    }

    private struct Entry: Codable {
        let latitude: Double
        let longitude: Double
        let mapKitID: String?
        let title: String
        let address: String?
        let isApproximate: Bool?
        let selectedAt: Date?
        let resolvedPlace: ResolvedPlace?

        init(_ selection: Selection) {
            let place = selection.place
            latitude = place.coordinate.latitude
            longitude = place.coordinate.longitude
            if case let .mapKit(id) = place.id {
                mapKitID = id
            } else {
                mapKitID = nil
            }
            title = place.title
            address = place.address
            isApproximate = place.isApproximate ? true : nil
            selectedAt = selection.selectedAt
            resolvedPlace = selection.resolvedPlace
        }

        var selection: Selection? {
            guard let coordinate = GeoCoordinate(latitude: latitude, longitude: longitude) else { return nil }
            let id = mapKitID.map(PlaceIdentity.mapKit) ?? .coordinate(coordinate)
            let place = MapPlace(id: id, title: title, coordinate: coordinate,
                                 address: address, isApproximate: isApproximate ?? false)
            return Selection(place: place, selectedAt: selectedAt, resolvedPlace: resolvedPlace)
        }
    }
}
