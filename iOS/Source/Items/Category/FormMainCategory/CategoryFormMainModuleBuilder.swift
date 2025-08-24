import UIKit

final class CategoryFormMainModuleBuilder {

    func build(preloadSeedData: Bool = false) -> CategoryFormMainViewController {
        let repository = InMemoryCategoryRepository()
        if preloadSeedData {
            repository.preloadSeedData()
        }

        let interactor = CategoryFormMainInteractor(repository: repository)
        let mapper = CategoryFormMainMapper()
        let presenter = CategoryFormMainPresenter(interactor: interactor, mapper: mapper)

        let viewController = CategoryFormMainViewController()
        viewController.presenter = presenter

        presenter.delegate = viewController
        interactor.output = presenter
        presenter.view = viewController

        return viewController
    }
}