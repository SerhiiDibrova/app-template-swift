import Foundation

public final class FormSecondCategoryViewModel {
    private let fetcher: Fetcher<SecondCategory>
    public private(set) var items: [SecondCategory] = []
    public var onItemsUpdated: (([SecondCategory]) -> Void)?

    public init(fetcher: Fetcher<SecondCategory>) {
        self.fetcher = fetcher
    }

    public func load() {
        fetcher.fetchAll { [weak self] items in
            guard let self = self else { return }
            self.items = items
            DispatchQueue.main.async {
                self.onItemsUpdated?(items)
            }
        }
    }
}