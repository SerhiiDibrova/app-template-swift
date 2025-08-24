package com.app.secondcategory
import Foundation

struct MasterCategory {
    var id: String
    var name: String
}

struct SecondCategory {
    var id: String
    var name: String
    var masterId: String
}

struct FormSecondCategoryDTO {
    var id: String?
    var name: String
    var masterId: String?
}

protocol MasterCategoryRepoProtocol {
    func fetchAll(completion: @escaping (Result<[MasterCategory], Error>) -> Void)
}

protocol SecondCategoryRepoProtocol {
    func fetchAll(completion: @escaping (Result<[SecondCategory], Error>) -> Void)
    func save(_ category: SecondCategory, completion: @escaping (Result<SecondCategory, Error>) -> Void)
    func delete(_ category: SecondCategory, completion: @escaping (Result<Void, Error>) -> Void)
}

class FillEntityMapper {
    func mapToDomain(_ dto: FormSecondCategoryDTO, existing: SecondCategory?) -> SecondCategory {
        let master = dto.masterId ?? existing?.masterId ?? ""
        if var existing = existing {
            existing.name = dto.name
            existing.masterId = master
            if let id = dto.id {
                existing.id = id
            }
            return existing
        } else {
            let id = dto.id ?? UUID().uuidString
            return SecondCategory(id: id, name: dto.name, masterId: master)
        }
    }

    func mapToDTO(_ domain: SecondCategory) -> FormSecondCategoryDTO {
        FormSecondCategoryDTO(id: domain.id, name: domain.name, masterId: domain.masterId)
    }
}

class QueryFilter {
    func filter(_ items: [SecondCategory], search: String, masterCategoryId: String?) -> [SecondCategory] {
        let s = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return items.filter { sc in
            let matchesSearch = s.isEmpty || sc.name.lowercased().contains(s)
            let matchesMaster = (masterCategoryId == nil) || (masterCategoryId!.isEmpty) || (sc.masterId == masterCategoryId!)
            return matchesSearch && matchesMaster
        }
    }
}

struct Localizer {
    static func localized(_ key: String) -> String {
        return key
    }
}

class SecondCategoryViewModel {
    private let secondCategoryRepo: SecondCategoryRepoProtocol
    private let masterCategoryRepo: MasterCategoryRepoProtocol
    private let fillMapper: FillEntityMapper
    private let queryFilter: QueryFilter

    private var allMasterCategories: [MasterCategory] = []
    private var allSecondCategories: [SecondCategory] = []

    private var editingOriginal: SecondCategory?
    private var editingDTO: FormSecondCategoryDTO?

    private var validationErrors: [String: String] = [:] {
        didSet {
            onValidationErrorsChanged?(validationErrors)
        }
    }

    var searchText: String = "" {
        didSet { refreshFiltered() }
    }
    var selectedMasterCategoryId: String? = nil {
        didSet { refreshFiltered() }
    }

    private var filteredSecondCategories: [SecondCategory] = []

    var onSecondCategoriesChanged: (([SecondCategory]) -> Void)?
    var onMasterCategoriesChanged: (([MasterCategory]) -> Void)?
    var onDetailUpdated: ((FormSecondCategoryDTO?) -> Void)?
    var onValidationErrorsChanged: (([String: String]) -> Void)?
    var onSaveCompleted: ((Bool, String?) -> Void)?
    var onDeleteCompleted: ((Bool, String?) -> Void)?
    var onError: ((String) -> Void)?

    init(secondCategoryRepo: SecondCategoryRepoProtocol,
         masterCategoryRepo: MasterCategoryRepoProtocol,
         fillMapper: FillEntityMapper = FillEntityMapper(),
         queryFilter: QueryFilter = QueryFilter()) {
        self.secondCategoryRepo = secondCategoryRepo
        self.masterCategoryRepo = masterCategoryRepo
        self.fillMapper = fillMapper
        self.queryFilter = queryFilter
    }

    func loadData() {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let group = DispatchGroup()
            var masters: [MasterCategory] = []
            var seconds: [SecondCategory] = []
            var masterError: Error?
            var secondError: Error?

            group.enter()
            self.masterCategoryRepo.fetchAll { result in
                switch result {
                case .success(let m):
                    masters = m
                case .failure(let err):
                    masterError = err
                }
                group.leave()
            }

            group.enter()
            self.secondCategoryRepo.fetchAll { result in
                switch result {
                case .success(let s):
                    seconds = s
                case .failure(let err):
                    secondError = err
                }
                group.leave()
            }

            group.notify(queue: DispatchQueue.main) {
                self.allMasterCategories = masters
                self.allSecondCategories = seconds
                self.filteredSecondCategories = self.queryFilter.filter(self.allSecondCategories, search: self.searchText, masterCategoryId: self.selectedMasterCategoryId)
                self.onMasterCategoriesChanged?(masters)
                self.onSecondCategoriesChanged?(self.filteredSecondCategories)
                if let err = masterError {
                    self.onError?(err.localizedDescription)
                } else if let err2 = secondError {
                    self.onError?(err2.localizedDescription)
                }
            }
        }
    }

    func startEditing(_ category: SecondCategory?) {
        self.editingOriginal = category
        if let c = category {
            self.editingDTO = fillMapper.mapToDTO(c)
        } else {
            self.editingDTO = FormSecondCategoryDTO(id: nil, name: "", masterId: nil)
        }
        self.refreshValidation()
        self.onDetailUpdated?(self.editingDTO)
    }

    func updateEditingName(_ name: String) {
        if editingDTO != nil {
            editingDTO?.name = name
            onDetailUpdated?(editingDTO)
            refreshValidation()
        }
    }

    func updateEditingMasterId(_ masterId: String) {
        if editingDTO != nil {
            editingDTO?.masterId = masterId
            onDetailUpdated?(editingDTO)
            refreshValidation()
        }
    }

    func saveEditing() {
        guard let dto = editingDTO else {
            onSaveCompleted?(false, Localizer.localized("No data to save"))
            return
        }
        refreshValidation()
        if !validationErrors.isEmpty {
            onSaveCompleted?(false, Localizer.localized("Validation failed"))
            return
        }

        let domain = fillMapper.mapToDomain(dto, existing: editingOriginal)
        secondCategoryRepo.save(domain) { [weak self] result in
            switch result {
            case .success(let saved):
                DispatchQueue.main.async {
                    self?.updateInMemoryWithSaved(saved)
                    self?.onSaveCompleted?(true, nil)
                    self?.startEditing(nil)
                    self?.refreshFromServerAfterSave()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.onSaveCompleted?(false, error.localizedDescription)
                }
            }
        }
    }

    func deleteEditing() {
        guard let toDelete = editingOriginal else {
            onDeleteCompleted?(false, Localizer.localized("Nothing to delete"))
            return
        }
        secondCategoryRepo.delete(toDelete) { [weak self] result in
            switch result {
            case .success:
                DispatchQueue.main.async {
                    self?.allSecondCategories.removeAll { $0.id == toDelete.id }
                    self?.refreshFiltered()
                    self?.editingOriginal = nil
                    self?.editingDTO = nil
                    self?.onDetailUpdated?(nil)
                    self?.onDeleteCompleted?(true, nil)
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.onDeleteCompleted?(false, error.localizedDescription)
                }
            }
        }
    }

    func cancelEditing() {
        editingOriginal = nil
        editingDTO = nil
        onDetailUpdated?(nil)
        validationErrors = [:]
    }

    private func refreshFiltered() {
        filteredSecondCategories = queryFilter.filter(allSecondCategories, search: searchText, masterCategoryId: selectedMasterCategoryId)
        onSecondCategoriesChanged?(filteredSecondCategories)
    }

    private func updateInMemoryWithSaved(_ saved: SecondCategory) {
        if let idx = allSecondCategories.firstIndex(where: { $0.id == saved.id }) {
            allSecondCategories[idx] = saved
        } else {
            allSecondCategories.append(saved)
        }
        refreshFiltered()
    }

    private func refreshValidation() {
        var errors: [String: String] = [:]
        if let dto = editingDTO {
            if dto.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                errors["name"] = Localizer.localized("Name is required")
            }
            if (dto.masterId?.isEmpty ?? true) {
                errors["masterId"] = Localizer.localized("Master category is required")
            }
        }
        self.validationErrors = errors
    }

    private func refreshFromServerAfterSave() {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let group = DispatchGroup()
            var masters: [MasterCategory] = []
            var seconds: [SecondCategory] = []
            var masterError: Error?
            var secondError: Error?

            group.enter()
            self.masterCategoryRepo.fetchAll { result in
                switch result {
                case .success(let m):
                    masters = m
                case .failure(let err):
                    masterError = err
                }
                group.leave()
            }

            group.enter()
            self.secondCategoryRepo.fetchAll { result in
                switch result {
                case .success(let s):
                    seconds = s
                case .failure(let err):
                    secondError = err
                }
                group.leave()
            }

            group.notify(queue: DispatchQueue.main) {
                self.allMasterCategories = masters
                self.allSecondCategories = seconds
                self.filteredSecondCategories = self.queryFilter.filter(self.allSecondCategories, search: self.searchText, masterCategoryId: self.selectedMasterCategoryId)
                self.onMasterCategoriesChanged?(masters)
                self.onSecondCategoriesChanged?(self.filteredSecondCategories)
                if let err = masterError {
                    self.onError?(err.localizedDescription)
                } else if let err2 = secondError {
                    self.onError?(err2.localizedDescription)
                }
            }
        }
    }
}