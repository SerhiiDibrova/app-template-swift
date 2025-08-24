package MasterCategoryModule

public protocol MasterCategoriesRepo {
    associatedtype DomainType
    func fetchAllMasterCategories(completion: @escaping (Result<[DomainType], Error>) -> Void)
}

public protocol FillEntityMapper {
    associatedtype DomainType
    associatedtype UIModel
    func mapFromDomain(_ domain: DomainType) -> UIModel
}

public final class MasterCategoryViewModel<Repo: MasterCategoriesRepo, Mapper: FillEntityMapper>: MasterCategoryViewModelProtocol where Repo.DomainType == Mapper.DomainType {
    private let repo: Repo
    private let mapper: Mapper

    private var allMasterCategories: [Mapper.UIModel] = []
    private var filteredMasterCategories: [Mapper.UIModel] = []
    private var currentSearchText: String = ""

    public var onDataUpdated: (() -> Void)?
    public var onError: ((String) -> Void)?

    public init(repo: Repo, mapper: Mapper) {
        self.repo = repo
        self.mapper = mapper
        self.loadData()
    }

    public var currentData: [Mapper.UIModel] {
        return filteredMasterCategories
    }

    public func loadData() {
        repo.fetchAllMasterCategories { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let domainItems):
                let uiItems = domainItems.map { self.mapper.mapFromDomain($0) }
                DispatchQueue.main.async {
                    self.allMasterCategories = uiItems
                    let trimmed = self.currentSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
                    if trimmed.isEmpty {
                        self.filteredMasterCategories = uiItems
                    } else {
                        self.filteredMasterCategories = uiItems.filter { self.matchesSearch($0, trimmed.lowercased()) }
                    }
                    self.onDataUpdated?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.onError?(self.userFriendlyErrorMessage(error))
                }
            }
        }
    }

    public func filterData(with text: String) {
        currentSearchText = text
        let search = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if search.isEmpty {
                self.filteredMasterCategories = self.allMasterCategories
            } else {
                self.filteredMasterCategories = self.allMasterCategories.filter { self.matchesSearch($0, search) }
            }
            self.onDataUpdated?()
        }
    }

    public func refresh() {
        currentSearchText = ""
        loadData()
    }

    private func matchesSearch(_ item: Mapper.UIModel, _ search: String) -> Bool {
        let mirror = Mirror(reflecting: item)
        for child in mirror.children {
            if let valueStr = stringValue(from: child.value) {
                if valueStr.lowercased().contains(search) {
                    return true
                }
            }
        }
        return false
    }

    private func stringValue(from value: Any) -> String? {
        if let s = value as? String {
            return s
        }
        let m = Mirror(reflecting: value)
        if m.displayStyle == .optional, let first = m.children.first {
            return stringValue(from: first.value)
        }
        return String(describing: value)
    }

    private func userFriendlyErrorMessage(_ error: Error) -> String {
        return "Unable to load data. Please try again."
    }
}

internal protocol MasterCategoryViewModelProtocol { }