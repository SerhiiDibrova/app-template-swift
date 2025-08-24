// package: Swift
import Foundation

public protocol Fetcher {
    func fetchItems() -> [String]
}

public final class StaticFetcher: Fetcher {
    public init() {}
    public func fetchItems() -> [String] {
        return ["Default Item"]
    }
}