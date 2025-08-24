public struct DomainProduct: Equatable {
    public let id: String
    public let name: String
    public let price: Double

    public init(id: String, name: String, price: Double) {
        self.id = id
        self.name = name
        self.price = price
    }
}

public struct UIProduct: Equatable {
    public let id: String
    public let displayName: String
    public let price: Double

    public init(id: String, displayName: String, price: Double) {
        self.id = id
        self.displayName = displayName
        self.price = price
    }
}

public protocol FillEntityMapper {
    associatedtype Domain
    associatedtype UIModel

    func mapFromDomain(_ domain: Domain) -> UIModel
    func mapToDomain(_ uiModel: UIModel) -> Domain
}

public protocol ProductsRepoProtocol {
    associatedtype DomainProduct
    associatedtype UIProduct
    associatedtype Mapper: FillEntityMapper where Mapper.Domain == DomainProduct, Mapper.UIModel == UIProduct

    var mapper: Mapper { get }

    func fetchAllProducts() -> [UIProduct]
    func fetchProductCount() -> Int
    func createProduct(_ product: DomainProduct) -> Void
    func fetchProduct(byId id: String) -> UIProduct?
    func updateProduct(_ product: DomainProduct) -> Void
    func deleteProduct(byId id: String) -> Void
}

public struct ProductMapper: FillEntityMapper {
    public typealias Domain = DomainProduct
    public typealias UIModel = UIProduct

    public init() {}

    public func mapFromDomain(_ domain: DomainProduct) -> UIProduct {
        UIProduct(id: domain.id, displayName: domain.name, price: domain.price)
    }

    public func mapToDomain(_ uiModel: UIProduct) -> DomainProduct {
        DomainProduct(id: uiModel.id, name: uiModel.displayName, price: uiModel.price)
    }
}

public final class InMemoryProductsRepository<MapperType: FillEntityMapper>: ProductsRepoProtocol where MapperType.Domain == DomainProduct, MapperType.UIModel == UIProduct {
    public let mapper: MapperType
    private var storage: [String: DomainProduct] = [:]

    public init(mapper: MapperType, initial: [DomainProduct] = []) {
        self.mapper = mapper
        for p in initial {
            storage[p.id] = p
        }
    }

    public func fetchAllProducts() -> [UIProduct] {
        storage.values.map { mapper.mapFromDomain($0) }
    }

    public func fetchProductCount() -> Int {
        storage.count
    }

    public func createProduct(_ product: DomainProduct) {
        storage[product.id] = product
    }

    public func fetchProduct(byId id: String) -> UIProduct? {
        guard let domain = storage[id] else { return nil }
        return mapper.mapFromDomain(domain)
    }

    public func updateProduct(_ product: DomainProduct) {
        storage[product.id] = product
    }

    public func deleteProduct(byId id: String) {
        storage.removeValue(forKey: id)
    }
}

public final class AnyProductsRepo<DomainProductType, UIProductType> {
    private let _fetchAll: () -> [UIProductType]
    private let _fetchCount: () -> Int
    private let _create: (DomainProductType) -> Void
    private let _fetchById: (String) -> UIProductType?
    private let _update: (DomainProductType) -> Void
    private let _delete: (String) -> Void

    public init<Repo: ProductsRepoProtocol>(_ repo: Repo) where Repo.DomainProduct == DomainProductType, Repo.UIProduct == UIProductType {
        self._fetchAll = { repo.fetchAllProducts() }
        self._fetchCount = { repo.fetchProductCount() }
        self._create = { repo.createProduct($0) }
        self._fetchById = { repo.fetchProduct(byId: $0) }
        self._update = { repo.updateProduct($0) }
        self._delete = { repo.deleteProduct(byId: $0) }
    }

    public func fetchAllProducts() -> [UIProductType] { _fetchAll() }
    public func fetchProductCount() -> Int { _fetchCount() }
    public func createProduct(_ product: DomainProductType) { _create(product) }
    public func fetchProduct(byId id: String) -> UIProductType? { _fetchById(id) }
    public func updateProduct(_ product: DomainProductType) { _update(product) }
    public func deleteProduct(byId id: String) { _delete(id) }
}