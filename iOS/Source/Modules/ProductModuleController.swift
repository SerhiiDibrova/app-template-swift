import UIKit

struct ProductDTO {
    var id: String?
    var name: String
    var price: Double
    var categoryId: String?
}

struct Product {
    var id: String
    var name: String
    var price: Double
    var categoryId: String?
}

struct Category {
    var id: String
    var name: String
}

protocol FillEntityMapper {
    func map(_ input: ProductDTO) -> Product
}

protocol ProductsRepo {
    func fetchAll() -> [Product]
    func add(_ product: Product)
    func update(_ product: Product)
    func delete(_ product: Product)
}

protocol CategoriesRepo {
    func fetchAll() -> [Category]
}

protocol Shell {
    func refreshKPI()
    func hasPermission(_ permission: String) -> Bool
}

protocol Localization {
    func localized(_ key: String) -> String
}

protocol KPIRefreshTriggerable {
    func triggerKPIRefresh()
}

class SimpleProductMapper: FillEntityMapper {
    func map(_ input: ProductDTO) -> Product {
        let id = input.id ?? UUID().uuidString
        return Product(id: id, name: input.name, price: input.price, categoryId: input.categoryId)
    }
}

class InMemoryProductsRepo: ProductsRepo {
    private var products: [Product] = []
    
    func fetchAll() -> [Product] {
        return products
    }
    
    func add(_ product: Product) {
        products.append(product)
    }
    
    func update(_ product: Product) {
        if let idx = products.firstIndex(where: { $0.id == product.id }) {
            products[idx] = product
        }
    }
    
    func delete(_ product: Product) {
        products.removeAll { $0.id == product.id }
    }
}

class InMemoryCategoriesRepo: CategoriesRepo {
    private var categories: [Category] = [
        Category(id: "c1", name: "Electronics"),
        Category(id: "c2", name: "Books"),
        Category(id: "c3", name: "Home")
    ]
    
    func fetchAll() -> [Category] {
        return categories
    }
}

class SimpleLocalization: Localization {
    private let dict: [String: String] = [
        "ProductModule_Title": "Products",
        "ProductModule_Add": "Add",
        "ProductModule_Edit": "Edit",
        "ProductModule_Delete": "Delete",
        "ProductModule_Save": "Save",
        "ProductModule_Cancel": "Cancel",
        "ProductModule_SelectCategory": "Select Category",
        "ProductModule_Choose": "Choose",
        "ProductModule_NoPermission": "You do not have permission for this action.",
        "ProductModule_NoCategories": "No categories available.",
        "ProductModule_Name": "Name",
        "ProductModule_Price": "Price"
    ]
    
    func localized(_ key: String) -> String {
        return dict[key] ?? key
    }
}

class AppShell: Shell {
    func refreshKPI() {
        // Implement KPI refresh logic
    }
    
    func hasPermission(_ permission: String) -> Bool {
        // Implement permission check logic
        return true
    }
}

class ProductModuleController: UIViewController, UITableViewDataSource, UITableViewDelegate, KPIRefreshTriggerable {
    private let mapper: FillEntityMapper
    private let productsRepo: ProductsRepo
    private let categoriesRepo: CategoriesRepo
    private weak var shell: Shell?
    private let localization: Localization
    
    private var tableView: UITableView = UITableView()
    private var products: [Product] = []
    private var isLoaded: Bool = false
    
    init(mapper: FillEntityMapper,
         productsRepo: ProductsRepo,
         categoriesRepo: CategoriesRepo,
         shell: Shell,
         localization: Localization) {
        self.mapper = mapper
        self.productsRepo = productsRepo
        self.categoriesRepo = categoriesRepo
        self.shell = shell
        self.localization = localization
        super.init(nibName: nil, bundle: nil)
        self.title = localization.localized("ProductModule_Title")
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        navigationItem.title = localization.localized("ProductModule_Title")
        let addButton = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(onAddTapped))
        addButton.accessibilityLabel = localization.localized("ProductModule_Add")
        navigationItem.rightBarButtonItem = addButton
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leftAnchor.constraint(equalTo: view.leftAnchor),
            tableView.rightAnchor.constraint(equalTo: view.rightAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !isLoaded {
            loadData()
            isLoaded = true
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cleanup()
    }
    
    private func loadData() {
        products = productsRepo.fetchAll()
        tableView.reloadData()
    }
    
    private func cleanup() {
        products.removeAll()
        tableView.reloadData()
        isLoaded = false
    }
    
    // UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return products.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellIdentifier = "ProductCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier) ?? UITableViewCell(style: .subtitle, reuseIdentifier: cellIdentifier)
        let product = products[indexPath.row]
        cell.textLabel?.text = product.name
        if let categoryId = product.categoryId {
            let categoryName = categoryNameForId(categoryId)
            cell.detailTextLabel?.text = "\(categoryName) • \(product.price)"
        } else {
            cell.detailTextLabel?.text = "\(product.price)"
        }
        return cell
    }
    
    private func categoryNameForId(_ id: String) -> String {
        let categories = categoriesRepo.fetchAll()
        return categories.first(where: { $0.id == id })?.name ?? id
    }
    
    // UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let product = products[indexPath.row]
        presentProductDialog(existingProduct: product)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    // Editing actions (delete)
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            guard let shell = shell else { return }
            if !shell.hasPermission("delete_product") {
                showNoPermissionAlert()
                return
            }
            let product = products[indexPath.row]
            productsRepo.delete(product)
            loadData()
            shell.refreshKPI()
        }
    }
    
    private func showNoPermissionAlert() {
        let alert = UIAlertController(title: nil, message: localization.localized("ProductModule_NoPermission"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: localization.localized("ProductModule_Cancel"), style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    @objc private func onAddTapped() {
        guard let shell = shell else { return }
        if !shell.hasPermission("add_product") {
            showNoPermissionAlert()
            return
        }
        presentProductDialog(existingProduct: nil)
    }
    
    private func presentProductDialog(existingProduct: Product?) {
        var chosenCategoryId: String? = existingProduct?.categoryId
        
        let isEditing = existingProduct != nil
        let titleKey = isEditing ? "ProductModule_Edit" : "ProductModule_Add"
        let alert = UIAlertController(title: localization.localized(titleKey), message: nil, preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = self.localization.localized("ProductModule_Name")
            textField.text = existingProduct?.name
        }
        alert.addTextField { textField in
            textField.placeholder = self.localization.localized("ProductModule_Price")
            if let price = existingProduct?.price {
                textField.text = String(price)
            }
            textField.keyboardType = .decimalPad
        }
        
        alert.addAction(UIAlertAction(title: localization.localized("ProductModule_Save"), style: .default, handler: { [weak self, weak alert] _ in
            guard let self = self, let alert = alert else { return }
            // Permission check per operation
            if isEditing {
                if let perm = self.shell?.hasPermission("edit_product"), !perm {
                    self.showNoPermissionAlert()
                    return
                }
            } else {
                if let perm = self.shell?.hasPermission("add_product"), !perm {
                    self.showNoPermissionAlert()
                    return
                }
            }
            guard let name = alert.textFields?[0].text, !name.isEmpty else { return }
            let priceText = alert.textFields?[1].text ?? "0"
            let price = Double(priceText) ?? 0.0
            
            guard let categoryId = chosenCategoryId else {
                let info = UIAlertController(title: nil, message: self.localization.localized("ProductModule_SelectCategory"), preferredStyle: .alert)
                info.addAction(UIAlertAction(title: self.localization.localized("ProductModule_Cancel"), style: .cancel, handler: nil))
                self.present(info, animated: true, completion: nil)
                return
            }
            
            let dto = ProductDTO(id: existingProduct?.id, name: name, price: price, categoryId: categoryId)
            let product = self.mapper.map(dto)
            if isEditing {
                self.productsRepo.update(product)
            } else {
                self.productsRepo.add(product)
            }
            self.loadData()
            self.shell?.refreshKPI()
        }))
        
        alert.addAction(UIAlertAction(title: localization.localized("ProductModule_Cancel"), style: .cancel, handler: nil))
        
        // Category selection flow
        alert.addAction(UIAlertAction(title: localization.localized("ProductModule_SelectCategory"), style: .default, handler: { [weak self] _ in
            guard let self = self else { return }
            let categories = self.categoriesRepo.fetchAll()
            if categories.isEmpty {
                let info = UIAlertController(title: nil, message: self.localization.localized("ProductModule_NoCategories"), preferredStyle: .alert)
                info.addAction(UIAlertAction(title: self.localization.localized("ProductModule_Cancel"), style: .cancel, handler: nil))
                self.present(info, animated: true, completion: nil)
                return
            }
            let catAlert = UIAlertController(title: self.localization.localized("ProductModule_SelectCategory"), message: nil, preferredStyle: .alert)
            for cat in categories {
                catAlert.addAction(UIAlertAction(title: cat.name, style: .default, handler: { _ in
                    chosenCategoryId = cat.id
                }))
            }
            catAlert.addAction(UIAlertAction(title: self.localization.localized("ProductModule_Cancel"), style: .cancel, handler: nil))
            self.present(catAlert, animated: true, completion: nil)
        }))
        
        present(alert, animated: true, completion: nil)
    }
    
    func triggerKPIRefresh() {
        shell?.refreshKPI()
    }
}