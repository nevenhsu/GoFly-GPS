import Foundation
import Testing
@testable import GoFlyCore

@MainActor
struct CandidateControllerTests {
    private struct NoResults: PlaceSearching {
        func search(query: String) async throws -> [MapPlace] { [] }
    }

    private actor RetryingSearch: PlaceSearching {
        private(set) var queries: [String] = []

        func search(query: String) async throws -> [MapPlace] {
            queries.append(query)
            switch queries.count {
            case 1: throw URLError(.notConnectedToInternet)
            case 2: throw URLError(.cancelled)
            default: return []
            }
        }
    }

    @Test func retryKeepsTheQueryAndDistinguishesOfflineFailureAndNoResults() async {
        let provider = RetryingSearch()
        let search = CandidateController(search: provider, debounce: .zero)
        let query = "Taipei 101"
        search.updateQuery(query)
        await finish(search)
        #expect(search.searchFailure == .noInternetConnection)

        search.retrySearch()
        #expect(search.isSearching)
        search.retrySearch()
        await finish(search)
        #expect(search.searchFailure == .other)

        search.retrySearch()
        await finish(search)
        #expect(search.searchFailure == nil)
        #expect(search.results.isEmpty)
        #expect(search.query == query)
        #expect(await provider.queries == [query, query, query])
    }

    private func finish(_ search: CandidateController) async {
        let clock = ContinuousClock()
        let deadline = clock.now + .seconds(1)
        while search.isSearching, clock.now < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
        #expect(!search.isSearching)
    }

    @Test func unchangedTextAfterSelectingAResultKeepsGoEnabled() throws {
        let search = CandidateController(search: NoResults(), debounce: .seconds(60))
        let coordinate = try #require(GeoCoordinate(latitude: 25.0340, longitude: 121.5645))
        search.updateQuery("taipei 101")
        #expect(!search.canGo)
        search.select(MapPlace(id: .coordinate(coordinate), title: "Taipei 101", coordinate: coordinate))
        #expect(search.canGo)
        // The field re-sends its text on focus loss.
        search.updateQuery("taipei 101")
        #expect(search.canGo)
        search.updateQuery("taipei 10")
        #expect(!search.canGo, "a real edit still requires a new selection")
    }
}
