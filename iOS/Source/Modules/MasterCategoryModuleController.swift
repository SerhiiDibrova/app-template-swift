package MasterCategoryModule
import Foundation

// Domain models
struct ThirdCategory {
    var id: String
    var name: String
}

struct SecondCategory {
    var id: String
    var name: String
    var thirdCategories: [ThirdCategory]
}

struct MasterCategory {
    var id: String
    var name: String
    var description: String?
    var secondCategories: [SecondCategory]
}

// UI models
struct ThirdCategoryUIModel {
    var id: String?
    var name: String
}

struct SecondCategoryUIModel {
    var id: String?
    var name: String
    var thirdCategories: [ThirdCategoryUIModel]
}

struct MasterCategoryUIModel {
    var id: String?
    var name: String
    var description: String?
    var secondCategories: [SecondCategoryUIModel]
}

// Input models
struct ThirdCategoryInput {
    var id: String?
    var name: String
}

struct SecondCategoryInput {
    var id: String?
    var name: String
    var thirdCategories: [ThirdCategoryInput]
}

struct MasterCategoryInput {
    var id: String?
    var name: String
    var description: String?
    var secondCategories: [SecondCategoryInput]
}

// Repositories
protocol MasterCategoriesRepo {
    func fetchAll(completion: @escaping (Result<[MasterCategory], Error>) -> Void)
    func create(_ master: MasterCategory, completion: @escaping (Result<MasterCategory, Error>) -> Void)
    func update(_ master: MasterCategory, completion: @escaping (Result<MasterCategory, Error>) -> Void)
    func delete(_ masterId: String, completion: @escaping (Result<Void, Error>) -> Void)
}

protocol VendorsRepo {
    func fetchAll(completion: @escaping (Result<[Vendor], Error>) -> Void)
}

protocol ThirdCategoriesRepo {
    func fetchAll(completion: @escaping (Result<[ThirdCategory], Error>) -> Void)
    func create(_ third: ThirdCategory, parentMasterId: String, completion: @escaping (Result<ThirdCategory, Error>) -> Void)
    func update(_ third: ThirdCategory, completion: @escaping (Result<ThirdCategory, Error>) -> Void)
    func delete(_ id: String, completion: @escaping (Result<Void, Error>) -> Void)
}

// Simple vendor model for VendorsRepo
struct Vendor {
    var id: String
    var name: String
}

// Mapper
class FillEntityMapper {
    func mapMasterCategoryInputToDomain(_ input: MasterCategoryInput) -> MasterCategory {
        let second = input.secondCategories.map { s -> SecondCategory in
            let third = s.thirdCategories.map { t -> ThirdCategory in
                ThirdCategory(id: t.id ?? UUID().uuidString, name: t.name)
            }
            return SecondCategory(id: s.id ?? UUID().uuidString, name: s.name, thirdCategories: third)
        }
        return MasterCategory(id: input.id ?? UUID().uuidString, name: input.name, description: input.description, secondCategories: second)
    }

    func mapMasterCategoryInputToDomainWithExplicitId(_ input: MasterCategoryInput, explicitId: String) -> MasterCategory {
        let second = input.secondCategories.map { s -> SecondCategory in
            let third = s.thirdCategories.map { t -> ThirdCategory in
                ThirdCategory(id: t.id ?? UUID().uuidString, name: t.name)
            }
            return SecondCategory(id: s.id ?? UUID().uuidString, name: s.name, thirdCategories: third)
        }
        return MasterCategory(id: explicitId, name: input.name, description: input.description, secondCategories: second)
    }

    func mapDomainToUI(_ domain: MasterCategory) -> MasterCategoryUIModel {
        let secondUI = domain.secondCategories.map { s -> SecondCategoryUIModel in
            let thirdUI = s.thirdCategories.map { t in
                ThirdCategoryUIModel(id: t.id, name: t.name)
            }
            return SecondCategoryUIModel(id: s.id, name: s.name, thirdCategories: thirdUI)
        }
        return MasterCategoryUIModel(id: domain.id, name: domain.name, description: domain.description, secondCategories: secondUI)
    }

    func mapUIToDomain(_ ui: MasterCategoryUIModel) -> MasterCategory {
        let second = ui.secondCategories.map { s -> SecondCategory in
            let third = s.thirdCategories.map { t -> ThirdCategory in
                ThirdCategory(id: t.id ?? UUID().uuidString, name: t.name)
            }
            return SecondCategory(id: s.id ?? UUID().uuidString, name: s.name, thirdCategories: third)
        }
        return MasterCategory(id: ui.id ?? UUID().uuidString, name: ui.name, description: ui.description, secondCategories: second)
    }
}

// Localized helper
struct Localized {
    static func t(_ key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }
}

// Permissions
enum Permission: Hashable {
    case read
    case create
    case update
    case delete
    case viewKPI
}

// Shell protocol for KPI refresh notification
protocol MasterCategoryModuleShellDelegate: AnyObject {
    func refreshKPIIfNeeded()
}

// Controller protocol exposed to shell
protocol MasterCategoryModuleControllerProtocol {
    func loadMasterCategories(completion: @escaping (Result<[MasterCategoryUIModel], Error>) -> Void)
    func createMasterCategory(_ input: MasterCategoryInput, completion: @escaping (Result<MasterCategoryUIModel, Error>) -> Void)
    func updateMasterCategory(_ input: MasterCategoryInput, completion: @escaping (Result<MasterCategoryUIModel, Error>) -> Void)
    func deleteMasterCategory(byId id: String, completion: @escaping (Result<Void, Error>) -> Void)
    func refreshData(completion: @escaping (Result<[MasterCategoryUIModel], Error>) -> Void)
    func refreshKPI(completion: @escaping (Result<Void, Error>) -> Void)
    func setPermissions(_ permissions: Set<Permission>)
}

// Error handling
enum ModuleError: Error, LocalizedError {
    case permissionDenied
    case invalidInput(String)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return Localized.t("Permission_Denied")
        case .invalidInput(let details):
            let base = Localized.t("Invalid_Input")
            return "\(base): \(details)"
        case .unknown(let msg):
            return msg
        }
    }
}

// MasterCategoryModuleController
class MasterCategoryModuleController: MasterCategoryModuleControllerProtocol {
    private let mapper: FillEntityMapper
    private let masterRepo: MasterCategoriesRepo
    private let vendorsRepo: VendorsRepo?
    private let thirdCategoriesRepo: ThirdCategoriesRepo?
    private weak var shellDelegate: MasterCategoryModuleShellDelegate?

    private var currentUIList: [MasterCategoryUIModel] = []
    private var permissions: Set<Permission> = [.read]

    init(mapper: FillEntityMapper,
         masterRepo: MasterCategoriesRepo,
         vendorsRepo: VendorsRepo? = nil,
         thirdCategoriesRepo: ThirdCategoriesRepo? = nil,
         shellDelegate: MasterCategoryModuleShellDelegate? = nil) {
        self.mapper = mapper
        self.masterRepo = masterRepo
        self.vendorsRepo = vendorsRepo
        self.thirdCategoriesRepo = thirdCategoriesRepo
        self.shellDelegate = shellDelegate
    }

    func setPermissions(_ permissions: Set<Permission>) {
        self.permissions = permissions
    }

    func loadMasterCategories(completion: @escaping (Result<[MasterCategoryUIModel], Error>) -> Void) {
        guard permissions.contains(.read) else {
            completion(.failure(ModuleError.permissionDenied))
            return
        }
        masterRepo.fetchAll { result in
            switch result {
            case .success(let masters):
                let uiList = masters.map { self.mapper.mapDomainToUI($0) }
                self.currentUIList = uiList
                completion(.success(uiList))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func createMasterCategory(_ input: MasterCategoryInput, completion: @escaping (Result<MasterCategoryUIModel, Error>) -> Void) {
        guard permissions.contains(.create) else {
            completion(.failure(ModuleError.permissionDenied))
            return
        }
        let domain = mapper.mapMasterCategoryInputToDomain(input)
        masterRepo.create(domain) { result in
            switch result {
            case .success(let created):
                self.refreshListAndNotifyKPI {
                    let ui = self.mapper.mapDomainToUI(created)
                    completion(.success(ui))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func updateMasterCategory(_ input: MasterCategoryInput, completion: @escaping (Result<MasterCategoryUIModel, Error>) -> Void) {
        guard permissions.contains(.update) else {
            completion(.failure(ModuleError.permissionDenied))
            return
        }
        guard let id = input.id, !id.isEmpty else {
            completion(.failure(ModuleError.invalidInput(Localized.t("MasterCategory_Update_InvalidId"))))
            return
        }
        let domain = mapper.mapMasterCategoryInputToDomainWithExplicitId(input, explicitId: id)
        masterRepo.update(domain) { result in
            switch result {
            case .success(let updated):
                self.refreshListAndNotifyKPI {
                    let ui = self.mapper.mapDomainToUI(updated)
                    completion(.success(ui))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func deleteMasterCategory(byId id: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard permissions.contains(.delete) else {
            completion(.failure(ModuleError.permissionDenied))
            return
        }
        masterRepo.delete(id) { result in
            switch result {
            case .success():
                self.refreshListAndNotifyKPI {
                    completion(.success(()))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func refreshData(completion: @escaping (Result<[MasterCategoryUIModel], Error>) -> Void) {
        loadMasterCategories { result in
            completion(result)
        }
    }

    func refreshKPI(completion: @escaping (Result<Void, Error>) -> Void) {
        if permissions.contains(.viewKPI) {
            shellDelegate?.refreshKPIIfNeeded()
        }
        completion(.success(()))
    }

    // Helpers
    private func refreshListAndNotifyKPI(completion: @escaping () -> Void) {
        loadMasterCategories { _ in
            // Notify KPI after mutation if permitted
            if self.permissions.contains(.viewKPI) {
                self.shellDelegate?.refreshKPIIfNeeded()
            }
            completion()
        }
    }
}