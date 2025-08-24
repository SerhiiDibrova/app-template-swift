package
import Foundation

struct Category {
    let id: Int
    let name: String
}

struct SubCategory {
    let id: Int
    let name: String
    let categoryId: Int
}

struct Vendor {
    let id: Int
    let name: String
}

struct Product {
    let id: Int?
    let name: String
    let sku: String
    let barcode: String
    let description: String
    let categoryId: Int?
    let subCategoryId: Int?
    let vendorId: Int?
    let cost: Decimal
    let price: Decimal
    let quantityOnHand: Int
    let reorderLevel: Int
}

protocol ProductRepository {
    func saveProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void)
}

protocol CategoryRepository {
    func fetchCategories(completion: @escaping (Result<[Category], Error>) -> Void)
}

protocol SubCategoryRepository {
    func fetchSubCategories(forCategoryId categoryId: Int, completion: @escaping (Result<[SubCategory], Error>) -> Void)
}

protocol VendorRepository {
    func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void)
}

struct ProductMapper {
    static func toDomain(viewModel: FormAddProductViewModel) -> Product? {
        guard let name = viewModel.productName, !name.isEmpty else { return nil }
        let c = viewModel.cost ?? Decimal(0)
        let p = viewModel.price ?? Decimal(0)
        let q = viewModel.quantityOnHand ?? 0
        let r = viewModel.reorderLevel ?? 0
        return Product(
            id: nil,
            name: name,
            sku: viewModel.sku ?? "",
            barcode: viewModel.barcode ?? "",
            description: viewModel.description ?? "",
            categoryId: viewModel.categoryId,
            subCategoryId: viewModel.subCategoryId,
            vendorId: viewModel.vendorId,
            cost: c,
            price: p,
            quantityOnHand: q,
            reorderLevel: r
        )
    }
}

final class DependencyContainer {
    static let shared = DependencyContainer()
    var productRepository: ProductRepository
    var categoryRepository: CategoryRepository
    var subCategoryRepository: SubCategoryRepository
    var vendorRepository: VendorRepository

    private init() {
        self.productRepository = InMemoryProductRepository()
        self.categoryRepository = InMemoryCategoryRepository()
        self.subCategoryRepository = InMemorySubCategoryRepository()
        self.vendorRepository = InMemoryVendorRepository()
    }

    // Allow injection for tests if needed
}

final class InMemoryProductRepository: ProductRepository {
    private var products: [Product] = []

    func saveProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) {
            let newId = (self.products.last?.id ?? 0) + 1
            let saved = Product(
                id: newId,
                name: product.name,
                sku: product.sku,
                barcode: product.barcode,
                description: product.description,
                categoryId: product.categoryId,
                subCategoryId: product.subCategoryId,
                vendorId: product.vendorId,
                cost: product.cost,
                price: product.price,
                quantityOnHand: product.quantityOnHand,
                reorderLevel: product.reorderLevel
            )
            self.products.append(saved)
            completion(.success(saved))
        }
    }
}

final class InMemoryCategoryRepository: CategoryRepository {
    func fetchCategories(completion: @escaping (Result<[Category], Error>) -> Void) {
        let categories = [
            Category(id: 1, name: "Beverages"),
            Category(id: 2, name: "Snacks"),
            Category(id: 3, name: "Household")
        ]
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.05) {
            completion(.success(categories))
        }
    }
}

final class InMemorySubCategoryRepository: SubCategoryRepository {
    func fetchSubCategories(forCategoryId categoryId: Int, completion: @escaping (Result<[SubCategory], Error>) -> Void) {
        let all = [
            SubCategory(id: 1, name: "Coffee", categoryId: 1),
            SubCategory(id: 2, name: "Tea", categoryId: 1),
            SubCategory(id: 3, name: "Chips", categoryId: 2),
            SubCategory(id: 4, name: "Cookies", categoryId: 2),
            SubCategory(id: 5, name: "Paper Goods", categoryId: 3)
        ]
        let filtered = all.filter { $0.categoryId == categoryId }
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.05) {
            completion(.success(filtered))
        }
    }
}

final class InMemoryVendorRepository: VendorRepository {
    func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void) {
        let vendors = [
            Vendor(id: 1, name: "Vendor A"),
            Vendor(id: 2, name: "Vendor B"),
            Vendor(id: 3, name: "Vendor C")
        ]
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.05) {
            completion(.success(vendors))
        }
    }
}

final class ProductValidator {
    func validate(_ vm: FormAddProductViewModel) -> [String: String] {
        var errors: [String: String] = [:]

        if let name = vm.productName?.trimmingCharacters(in: .whitespacesAndNewlines), name.isEmpty {
            errors["productName"] = "Product name is required"
        } else if vm.productName == nil || vm.productName!.isEmpty {
            errors["productName"] = "Product name is required"
        }

        if vm.cost == nil {
            errors["cost"] = "Cost is required"
        } else if vm.cost! < Decimal.zero {
            errors["cost"] = "Cost must be non-negative"
        }

        if vm.price == nil {
            errors["price"] = "Price is required"
        } else if vm.price! < Decimal.zero {
            errors["price"] = "Price must be non-negative"
        }

        if vm.quantityOnHand == nil {
            errors["quantityOnHand"] = "Quantity on hand is required"
        } else if vm.quantityOnHand! < 0 {
            errors["quantityOnHand"] = "Quantity on hand must be non-negative"
        }

        if vm.reorderLevel == nil {
            errors["reorderLevel"] = "Reorder level is required"
        } else if vm.reorderLevel! < 0 {
            errors["reorderLevel"] = "Reorder level must be non-negative"
        }

        if vm.categoryId == nil {
            errors["categoryId"] = "Category is required"
        }

        if vm.subCategoryId == nil {
            errors["subCategoryId"] = "Subcategory is required"
        }

        if vm.vendorId == nil {
            errors["vendorId"] = "Vendor is required"
        }

        return errors
    }
}

final class FormAddProductViewModel {
    public var isValid: Bool {
        validationErrors.isEmpty
    }

    // UI input fields
    var productName: String?
    var sku: String?
    var barcode: String?
    var description: String?
    var categoryId: Int?
    var subCategoryId: Int?
    var vendorId: Int?
    var cost: Decimal?
    var price: Decimal?
    var quantityOnHand: Int?
    var reorderLevel: Int?

    // Data sources
    var masterCategories: [Category] = []
    var subCategories: [SubCategory] = []
    var vendors: [Vendor] = []

    // Validation state
    private(set) var validationErrors: [String: String] = [:]

    // UI binding callbacks
    var onDataLoaded: (() -> Void)?
    var onValidationChanged: (() -> Void)?
    var onSaveCompleted: ((Result<Product, Error>) -> Void)?
    var onError: ((Error) -> Void)?
    var onCancel: (() -> Void)?

    init() {}

    // Data loading
    func loadMasterCategories() {
        DependencyContainer.shared.categoryRepository.fetchCategories { [weak self] result in
            switch result {
            case .success(let categories):
                self?.masterCategories = categories
                DispatchQueue.main.async {
                    self?.onDataLoaded?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.onError?(error)
                }
            }
        }
    }

    func loadVendors() {
        DependencyContainer.shared.vendorRepository.fetchVendors { [weak self] result in
            switch result {
            case .success(let vendors):
                self?.vendors = vendors
                DispatchQueue.main.async {
                    self?.onDataLoaded?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.onError?(error)
                }
            }
        }
    }

    func loadSubCategories(forMasterCategoryId id: Int) {
        DependencyContainer.shared.subCategoryRepository.fetchSubCategories(forCategoryId: id) { [weak self] result in
            switch result {
            case .success(let subs):
                self?.subCategories = subs
                DispatchQueue.main.async {
                    self?.onDataLoaded?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.onError?(error)
                }
            }
        }
    }

    func selectMasterCategory(_ id: Int) {
        self.categoryId = id
        self.subCategoryId = nil
        loadSubCategories(forMasterCategoryId: id)
    }

    // Validation
    func validate() -> Bool {
        let validator = ProductValidator()
        let errs = validator.validate(self)
        validationErrors = errs
        DispatchQueue.main.async {
            self.onValidationChanged?()
        }
        return errs.isEmpty
    }

    // Save
    func save() {
        if !validate() {
            return
        }
        guard let domain = ProductMapper.toDomain(viewModel: self) else {
            let err = NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid product data"])
            DispatchQueue.main.async {
                self.onError?(err)
            }
            return
        }
        DependencyContainer.shared.productRepository.saveProduct(domain) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let saved):
                    self?.onSaveCompleted?(.success(saved))
                case .failure(let error):
                    self?.onSaveCompleted?(.failure(error))
                }
            }
        }
    }

    // Reset
    func reset() {
        productName = nil
        sku = nil
        barcode = nil
        description = nil
        categoryId = nil
        subCategoryId = nil
        vendorId = nil
        cost = nil
        price = nil
        quantityOnHand = nil
        reorderLevel = nil
        validationErrors = [:]
        DispatchQueue.main.async {
            self.onValidationChanged?()
        }
    }

    // Cancel
    func cancel() {
        DispatchQueue.main.async {
            self.onCancel?()
        }
    }
}