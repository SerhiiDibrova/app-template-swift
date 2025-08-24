package CategoryFormMain

import Foundation

protocol CategoryFormMainView: AnyObject {
    func render(viewModel: CategoryFormMainViewModel)
    func showError(_ message: String)
    func navigateToEditCategory(_ category: CategoryUIModel)
    func presentCreateCategoryModal(withInitialName initialName: String?)
}

protocol CategoryFormMainInteractorOutput: AnyObject {
    func didFetchCategories(_ categories: [CategoryDomain])
    func didFailFetchingCategories(_ error: Error)
    func didPrepareCreateCategory(_ initialName: String?)
    func didPrepareEditCategory(_ category: CategoryDomain)
    func didDeleteCategory(withId id: String)
    func didFailDeletingCategory(_ error: Error)
}

protocol CategoryFormMainInteractor {
    var output: CategoryFormMainInteractorOutput? { get set }
    func fetchCategories()
    func beginCreateFlow()
    func beginEditFlow(for category: CategoryDomain)
    func deleteCategory(withId id: String)
}

protocol CategoryFormMainMapper {
    func toUIModel(_ domain: CategoryDomain) -> CategoryUIModel
}

struct CategoryDomain {
    let id: String
    let name: String
}

struct CategoryUIModel {
    let id: String
    let displayName: String
}

struct CategoryFormMainViewModel {
    let isLoading: Bool
    let categories: [CategoryUIModel]
}

final class CategoryFormMainPresenter {

    weak var view: CategoryFormMainView?
    private let interactor: CategoryFormMainInteractor
    private let mapper: CategoryFormMainMapper
    private var categories: [CategoryDomain] = []

    init(interactor: CategoryFormMainInteractor, mapper: CategoryFormMainMapper) {
        self.interactor = interactor
        self.mapper = mapper
    }

    func attachView(_ view: CategoryFormMainView) {
        self.view = view
    }

    func onViewDidLoad() {
        view?.render(viewModel: CategoryFormMainViewModel(isLoading: true, categories: []))
        interactor.fetchCategories()
    }

    func onAddCategoryTapped() {
        interactor.beginCreateFlow()
    }

    func onCategorySelected(at index: Int) {
        guard index >= 0, index < categories.count else { return }
        let domain = categories[index]
        interactor.beginEditFlow(for: domain)
    }

    func onDeleteCategory(at index: Int) {
        guard index >= 0, index < categories.count else { return }
        let domain = categories[index]
        interactor.deleteCategory(withId: domain.id)
    }

    // Public renderCategories method
    func renderCategories(_ viewModels: [CategoryUIModel]) {
        let viewModel = CategoryFormMainViewModel(isLoading: false, categories: viewModels)
        view?.render(viewModel: viewModel)
    }
}

extension CategoryFormMainPresenter: CategoryFormMainInteractorOutput {
    func didFetchCategories(_ categories: [CategoryDomain]) {
        self.categories = categories
        let viewModels = categories.map { mapper.toUIModel($0) }
        renderCategories(viewModels)
    }

    func didFailFetchingCategories(_ error: Error) {
        view?.showError(error.localizedDescription)
        renderCategories([])
    }

    func didPrepareCreateCategory(_ initialName: String?) {
        view?.presentCreateCategoryModal(withInitialName: initialName)
    }

    func didPrepareEditCategory(_ category: CategoryDomain) {
        let uiModel = mapper.toUIModel(category)
        view?.navigateToEditCategory(uiModel)
    }

    func didDeleteCategory(withId id: String) {
        if let idx = categories.firstIndex(where: { $0.id == id }) {
            categories.remove(at: idx)
            let viewModels = categories.map { mapper.toUIModel($0) }
            renderCategories(viewModels)
        }
    }

    func didFailDeletingCategory(_ error: Error) {
        view?.showError(error.localizedDescription)
    }
}