package VendorModule
import Foundation

public struct Vendor {
    public let id: String
    public var name: String
    public var email: String?
    public var address: String?

    public init(id: String, name: String, email: String? = nil, address: String? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.address = address
    }
}

public struct VendorUIModel {
    public var id: String?
    public var name: String
    public var email: String?
    public var address: String?

    public init(id: String? = nil, name: String, email: String? = nil, address: String? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.address = address
    }
}

public protocol VendorFillEntityMapper {
    func mapToDomain(_ ui: VendorUIModel) -> Vendor
    func mapToUI(_ domain: Vendor) -> VendorUIModel
}

public protocol VendorsRepo {
    func fetchVendors(completion: @escaping ([Vendor]) -> Void)
    func addVendor(_ vendor: Vendor, completion: @escaping (Result<Vendor, Error>) -> Void)
    func updateVendor(_ vendor: Vendor, completion: @escaping (Result<Vendor, Error>) -> Void)
    func deleteVendor(byId id: String, completion: @escaping (Result<Void, Error>) -> Void)
}

public protocol Localizable {
    func localized(_ key: String) -> String
}

public protocol PermissionsProvider {
    func canAddVendor() -> Bool
    func canEditVendor() -> Bool
    func canDeleteVendor() -> Bool
}

public protocol VendorModuleHostInterface {
    func refreshVendorData(completion: @escaping ([VendorUIModel]) -> Void)
    func triggerVendorKPIRefresh()
}

public class VendorModuleController: VendorModuleHostInterface {

    private let mapper: VendorFillEntityMapper
    private let repo: VendorsRepo
    private let permissions: PermissionsProvider
    private let localizer: Localizable

    private var kpiRefreshHandler: (() -> Void)?
    private var vendorListUpdateHandler: (([VendorUIModel]) -> Void)?

    private var isLoaded: Bool = false

    public init(mapper: VendorFillEntityMapper,
                repo: VendorsRepo,
                permissions: PermissionsProvider,
                localizer: Localizable) {
        self.mapper = mapper
        self.repo = repo
        self.permissions = permissions
        self.localizer = localizer
    }

    public func setVendorListUpdateHandler(_ handler: @escaping ([VendorUIModel]) -> Void) {
        self.vendorListUpdateHandler = handler
    }

    public func setKPIRefreshHandler(_ handler: @escaping () -> Void) {
        self.kpiRefreshHandler = handler
    }

    public func canAddVendor() -> Bool {
        return permissions.canAddVendor()
    }

    public func canEditVendor() -> Bool {
        return permissions.canEditVendor()
    }

    public func canDeleteVendor() -> Bool {
        return permissions.canDeleteVendor()
    }

    public func localized(_ key: String) -> String {
        return localizer.localized(key)
    }

    public func refreshVendorData(completion: @escaping ([VendorUIModel]) -> Void) {
        loadVendors(completion: completion)
    }

    public func triggerVendorKPIRefresh() {
        DispatchQueue.main.async { [weak self] in
            self?.kpiRefreshHandler?()
        }
    }

    private func loadVendors(completion: @escaping ([VendorUIModel]) -> Void) {
        repo.fetchVendors { [weak self] vendors in
            guard let self = self else { return }
            let uiModels = vendors.map { self.mapper.mapToUI($0) }
            DispatchQueue.main.async {
                self.vendorListUpdateHandler?(uiModels)
                completion(uiModels)
                self.isLoaded = true
            }
        }
    }

    public func addVendor(_ uiModel: VendorUIModel, completion: @escaping (Bool) -> Void) {
        let domain = mapper.mapToDomain(uiModel)
        repo.addVendor(domain) { [weak self] result in
            switch result {
            case .success(_):
                self?.loadVendors { _ in
                    DispatchQueue.main.async {
                        self?.kpiRefreshHandler?()
                        completion(true)
                    }
                }
            case .failure(_):
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }

    public func editVendor(_ uiModel: VendorUIModel, completion: @escaping (Bool) -> Void) {
        guard let _ = uiModel.id else {
            DispatchQueue.main.async { completion(false) }
            return
        }
        let domain = mapper.mapToDomain(uiModel)
        repo.updateVendor(domain) { [weak self] result in
            switch result {
            case .success(_):
                self?.loadVendors { _ in
                    DispatchQueue.main.async {
                        self?.kpiRefreshHandler?()
                        completion(true)
                    }
                }
            case .failure(_):
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }

    public func deleteVendor(_ uiModel: VendorUIModel, completion: @escaping (Bool) -> Void) {
        guard let id = uiModel.id else {
            DispatchQueue.main.async { completion(false) }
            return
        }
        repo.deleteVendor(byId: id) { [weak self] result in
            switch result {
            case .success():
                self?.loadVendors { _ in
                    DispatchQueue.main.async {
                        self?.kpiRefreshHandler?()
                        completion(true)
                    }
                }
            case .failure(_):
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }
}