import Foundation

final class MockFetcher: Fetcher {
    func fetchItems() -> [String] {
        return ["Hi there"]
    }
}