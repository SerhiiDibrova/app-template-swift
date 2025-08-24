import Foundation
import UIKit

struct DependencyContainer {
    static func makeFormSecondCategoryViewController() -> FormSecondCategoryViewController {
        let fetcher = SecondCategoryFetcher()
        let viewModel = FormSecondCategoryViewModel(fetcher: fetcher)
        let controller = FormSecondCategoryViewController(viewModel: viewModel)
        viewModel.onItemsUpdated = { [weak controller] items in
            controller?.updateUI(with: items)
        }
        return controller
    }
}