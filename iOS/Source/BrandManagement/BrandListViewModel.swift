import Foundation

public struct Brand: Identifiable, Equatable {
    public let id: UUID
    public var name: String
    public var description: String?
    
    public init(id: UUID, name: String, description: String? = nil) {
        self.id = id
        self.name = name
        self.description = description
    }
}

public struct BrandUIModel {
    public let id: UUID
    public let displayName: String
    public let detail: String?
    
    public init(id: UUID, displayName: String, detail: String?) {
        self.id = id
        self.displayName = displayName
        self.detail = detail
    }
}

public protocol BrandRepository {
    func fetchAllBrands(completion: @escaping ([Brand]) -> Void)
    func addBrand(_ brand: Brand, completion: @escaping () -> Void)
    func updateBrand(_ brand: Brand, completion: @escaping () -> Void)
    func deleteBrand(withId id: UUID, completion: @escaping () -> Void)
}

public final class BrandListViewModel {
    private let repository: BrandRepository
    private var allBrands: [Brand] = []
    private var filteredBrands: [Brand] = []
    
    public var onUpdate: (() -> Void)?
    
    public init(repository: BrandRepository) {
        self.repository = repository
        loadInitialData()
    }
    
    public var searchText: String = "" {
        didSet { applyFilter() }
    }
    
    private func sort(_ brands: [Brand]) -> [Brand] {
        brands.sorted { (a, b) -> Bool in
            let nameA = a.name.lowercased()
            let nameB = b.name.lowercased()
            if nameA != nameB {
                return nameA < nameB
            } else {
                return a.id.uuidString < b.id.uuidString
            }
        }
    }
    
    private func loadInitialData() {
        repository.fetchAllBrands { [weak self] brands in
            guard let self = self else { return }
            self.allBrands = self.sort(brands)
            self.applyFilter()
        }
    }
    
    private func applyFilter() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            filteredBrands = allBrands
        } else {
            let query = trimmed.lowercased()
            filteredBrands = allBrands.filter { brand in
                let nameMatch = brand.name.lowercased().contains(query)
                let descMatch = (brand.description ?? "").lowercased().contains(query)
                return nameMatch || descMatch
            }
        }
        filteredBrands = sort(filteredBrands)
        notifyUpdates()
    }
    
    private var isFiltering: Bool {
        return !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    public var brands: [BrandUIModel] {
        return isFiltering ? filteredUIModels : allUIModels
    }
    
    private var allUIModels: [BrandUIModel] {
        allBrands.map { BrandUIModel(id: $0.id, displayName: $0.name, detail: $0.description) }
    }
    
    private var filteredUIModels: [BrandUIModel] {
        filteredBrands.map { BrandUIModel(id: $0.id, displayName: $0.name, detail: $0.description) }
    }
    
    private func notifyUpdates() {
        onUpdate?()
    }
    
    public func refresh() {
        loadInitialData()
    }
    
    public func addBrand(name: String, description: String?) {
        let brand = Brand(id: UUID(), name: name, description: description)
        repository.addBrand(brand) { [weak self] in
            self?.refresh()
        }
    }
    
    public func updateBrand(_ uiModel: BrandUIModel, newName: String, newDescription: String?) {
        if let index = allBrands.firstIndex(where: { $0.id == uiModel.id }) {
            var brand = allBrands[index]
            brand.name = newName
            brand.description = newDescription
            repository.updateBrand(brand) { [weak self] in
                self?.refresh()
            }
        }
    }
    
    public func deleteBrand(_ uiModel: BrandUIModel) {
        repository.deleteBrand(withId: uiModel.id) { [weak self] in
            self?.refresh()
        }
    }
}