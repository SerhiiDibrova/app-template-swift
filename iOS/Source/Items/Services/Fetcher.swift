import Foundation

protocol Fetcher {
    associatedtype Item
    func fetchAll(completion: @escaping ([Item]) -> Void)
}

struct SecondCategory: Equatable {
    let id: Int
    let title: String
    let description: String?
}

final class SecondCategoryFetcher: Fetcher {
    typealias Item = SecondCategory

    private let items: [SecondCategory] = [
        SecondCategory(id: 1, title: "Beaches", description: "Sandy shores with turquoise water"),
        SecondCategory(id: 2, title: "Mountains", description: "Cold, rugged peaks"),
        SecondCategory(id: 3, title: "Cities", description: "Vibrant urban landscapes")
    ]

    func fetchAll(completion: @escaping ([SecondCategory]) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.25) {
            completion(self.items)
        }
    }
}