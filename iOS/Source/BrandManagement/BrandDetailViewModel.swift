package BrandManagement
import Foundation

final class Bindable<T> {
    var value: T {
        didSet { onChange?(value) }
    }
    var onChange: ((T) -> Void)?
    init(_ value: T) {
        self.value = value
    }
    func bind(_ listener: @escaping (T) -> Void) {
        self.onChange = listener
        listener(value)
    }
}

struct BrandUIModel {
    var id: String?
    var name: String
    var country: String
    var details: String

    init(id: String? = nil, name: String = "", country: String = "", details: String = "") {
        self.id = id
        self.name = name
        self.country = country
        self.details = details
    }
}

struct BrandEntity {
    var id: String?
    var name: String
    var country: String
    var details: String
}

protocol BrandRepositoryProtocol {
    func create(_ entity: BrandEntity, completion: @escaping (Result<Void, Error>) -> Void)
    func update(_ entity: BrandEntity, completion: @escaping (Result<Void, Error>) -> Void)
    func delete(_ entity: BrandEntity, completion: @escaping (Result<Void, Error>) -> Void)
}

final class BrandDetailViewModel {

    private let repository: BrandRepositoryProtocol

    let currentBrand = Bindable<BrandUIModel>(BrandUIModel())
    let isValid = Bindable<Bool>(false)
    let errorMessage = Bindable<String?>(nil)
    let successMessage = Bindable<String?>(nil)

    var onRefreshNeeded: (() -> Void)?

    init(repository: BrandRepositoryProtocol) {
        self.repository = repository
    }

    @discardableResult
    func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    func FillEntity(from ui: BrandUIModel, using _: Void) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    // Actual implementation to satisfy the design (single valid method)
    @discardableResult
    func FillEntityPublic(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntityPublic(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    func FillEntityPublic(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    // Clean up ambiguity by providing a clearly named public wrapper
    @discardableResult
    public func FillEntity(_ ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    @discardableResult
    public func FillEntity(from ui: BrandUIModel) -> BrandEntity {
        BrandEntity(id: ui.id, name: ui.name, country: ui.country, details: ui.details)
    }

    // Validation
    @discardableResult
    func validate() -> Bool {
        var messages: [String] = []
        let name = currentBrand.value.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            messages.append(NSLocalizedString("BrandNameRequired", comment: "Brand name is required"))
        }
        let country = currentBrand.value.country.trimmingCharacters(in: .whitespacesAndNewlines)
        if country.isEmpty {
            messages.append(NSLocalizedString("BrandCountryRequired", comment: "Brand country is required"))
        }

        if messages.isEmpty {
            isValid.value = true
            errorMessage.value = nil
            return true
        } else {
            isValid.value = false
            errorMessage.value = messages.joined(separator: "\n")
            return false
        }
    }

    func save() {
        successMessage.value = nil
        errorMessage.value = nil
        guard validate() else { return }

        let entity = FillEntityPublic(currentBrand.value)
        repository.create(entity) { [weak self] result in
            switch result {
            case .success:
                DispatchQueue.main.async {
                    self?.successMessage.value = NSLocalizedString("BrandCreated", comment: "Brand created successfully")
                    self?.onRefreshNeeded?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.errorMessage.value = error.localizedDescription
                }
            }
        }
    }

    func update() {
        successMessage.value = nil
        errorMessage.value = nil

        guard validate() else { return }
        guard let id = currentBrand.value.id, !id.isEmpty else {
            errorMessage.value = NSLocalizedString("BrandNotSelected", comment: "Select a brand to update")
            return
        }

        let entity = FillEntityPublic(currentBrand.value)
        repository.update(entity) { [weak self] result in
            switch result {
            case .success:
                DispatchQueue.main.async {
                    self?.successMessage.value = NSLocalizedString("BrandUpdated", comment: "Brand updated successfully")
                    self?.onRefreshNeeded?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.errorMessage.value = error.localizedDescription
                }
            }
        }
    }

    func delete() {
        successMessage.value = nil
        errorMessage.value = nil

        guard let id = currentBrand.value.id, !id.isEmpty else {
            errorMessage.value = NSLocalizedString("BrandNotSelected", comment: "Select a brand to delete")
            return
        }

        let entity = FillEntityPublic(currentBrand.value)
        repository.delete(entity) { [weak self] result in
            switch result {
            case .success:
                DispatchQueue.main.async {
                    self?.successMessage.value = NSLocalizedString("BrandDeleted", comment: "Brand deleted")
                    self?.clear()
                    self?.onRefreshNeeded?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.errorMessage.value = error.localizedDescription
                }
            }
        }
    }

    func clear() {
        currentBrand.value = BrandUIModel()
        errorMessage.value = nil
        successMessage.value = NSLocalizedString("BrandCleared", comment: "Brand form cleared")
    }
}