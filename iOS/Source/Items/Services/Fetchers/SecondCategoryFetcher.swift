import Foundation
import Models

class SecondCategoryFetcher: Fetcher<SecondCategory> {
    func fetchAll(completion: @escaping ([SecondCategory]) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let items = [SecondCategory(name: "Hi there")]
            completion(items)
        }
    }
}