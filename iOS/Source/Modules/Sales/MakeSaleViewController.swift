package
import UIKit
import Foundation

// MARK: - Placeholder domain models and repository protocols

enum StockError: Error {
    case insufficient
}

class Product {
    var id: String
    var name: String
    init(id: String, name: String) { self.id = id; self.name = name }
}

class Order {
    // Placeholder properties
}

class OrderLine {
    // Placeholder properties
}

protocol ProductsRepo {
    func availableProducts() -> [Product]
    func product(forId id: String) -> Product?
    func hasStock(productId: String, quantity: Int) -> Bool
    func deductStock(productId: String, quantity: Int) throws
    func validateAndDeductStock(productId: String, quantity: Int) throws
}

extension ProductsRepo {
    func validateAndDeductStock(productId: String, quantity: Int) throws {
        if hasStock(productId: productId, quantity: quantity) {
            try deductStock(productId: productId, quantity: quantity)
        } else {
            throw StockError.insufficient
        }
    }
}

protocol OrdersRepo {
    func createOrder(_ order: Order) throws -> Order
    func recordSale(_ order: Order) throws
    func cancelOrder(_ order: Order) throws
}

extension OrdersRepo {
    func cancelOrder(_ order: Order) throws { /* default no-op */ }
}

protocol FillEntity {
    func mapOrderLine(from model: SaleLineModel) -> OrderLine
    func mapOrder(lines: [OrderLine], customerName: String?) -> Order
}

// MARK: - Sale line model and cell

struct SaleLineModel {
    var productId: String
    var productName: String
    var quantity: Int
    var unitPrice: Decimal
    var discount: Decimal
    var tax: Decimal
    var isQuantityValid: Bool
    var isUnitPriceValid: Bool
    var isDiscountValid: Bool
    var isTaxValid: Bool

    init(productId: String, productName: String, quantity: Int, unitPrice: Decimal, discount: Decimal, tax: Decimal) {
        self.productId = productId
        self.productName = productName
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.discount = discount
        self.tax = tax
        self.isQuantityValid = true
        self.isUnitPriceValid = true
        self.isDiscountValid = true
        self.isTaxValid = true
    }
}

protocol SaleLineCellDelegate: AnyObject {
    func lineCellProductTapped(_ cell: SaleLineItemCell)
    func lineCell(_ cell: SaleLineItemCell, didUpdate model: SaleLineModel)
    func lineCellRequestedRemoval(_ cell: SaleLineItemCell)
}

class SaleLineItemCell: UITableViewCell {
    weak var delegate: SaleLineCellDelegate?
    var index: Int = 0
    private(set) var model: SaleLineModel = SaleLineModel(productId: "", productName: "", quantity: 1, unitPrice: 0, discount: 0, tax: 0)

    private let productButton: UIButton = UIButton(type: .system)
    private let quantityField: UITextField = UITextField()
    private let unitPriceField: UITextField = UITextField()
    private let discountField: UITextField = UITextField()
    private let taxField: UITextField = UITextField()
    private let removeButton: UIButton = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        productButton.setTitle("Select Product", for: .normal)
        productButton.addTarget(self, action: #selector(productTapped), for: .touchUpInside)

        quantityField.placeholder = "Qty"
        quantityField.keyboardType = .numberPad
        quantityField.borderStyle = .roundedRect
        quantityField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        quantityField.tag = 1

        unitPriceField.placeholder = "Unit Price"
        unitPriceField.keyboardType = .decimalPad
        unitPriceField.borderStyle = .roundedRect
        unitPriceField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        unitPriceField.tag = 2

        discountField.placeholder = "Discount"
        discountField.keyboardType = .decimalPad
        discountField.borderStyle = .roundedRect
        discountField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        discountField.tag = 3

        taxField.placeholder = "Tax"
        taxField.keyboardType = .decimalPad
        taxField.borderStyle = .roundedRect
        taxField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        taxField.tag = 4

        removeButton.setTitle("Remove", for: .normal)
        removeButton.addTarget(self, action: #selector(removeTapped), for: .touchUpInside)
        removeButton.setContentHuggingPriority(.required, for: .horizontal)

        let stack = UIStackView(arrangedSubviews: [productButton, quantityField, unitPriceField, discountField, taxField, removeButton])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        stack.distribution = .fillProportionally
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            productButton.widthAnchor.constraint(equalToConstant: 140),
            quantityField.widthAnchor.constraint(equalToConstant: 60),
            unitPriceField.widthAnchor.constraint(equalToConstant: 90),
            discountField.widthAnchor.constraint(equalToConstant: 90),
            taxField.widthAnchor.constraint(equalToConstant: 90)
        ])
    }

    func configure(with model: SaleLineModel, index: Int) {
        self.index = index
        self.model = model
        productButton.setTitle(model.productName.isEmpty ? "Select Product" : model.productName, for: .normal)
        quantityField.text = "\(model.quantity)"
        unitPriceField.text = "\(model.unitPrice)"
        discountField.text = "\(model.discount)"
        taxField.text = "\(model.tax)"
    }

    func update(with model: SaleLineModel) {
        self.model = model
        productButton.setTitle(model.productName.isEmpty ? "Select Product" : model.productName, for: .normal)
        quantityField.text = "\(model.quantity)"
        unitPriceField.text = "\(model.unitPrice)"
        discountField.text = "\(model.discount)"
        taxField.text = "\(model.tax)"
    }

    @objc private func productTapped() {
        delegate?.lineCellProductTapped(self)
    }

    @objc private func textChanged(_ sender: UITextField) {
        var updated = model
        let text = sender.text ?? ""
        switch sender.tag {
        case 1:
            if let val = Int(text) {
                updated.quantity = val
                updated.isQuantityValid = val > 0
            } else if text.isEmpty {
                updated.quantity = 0
                updated.isQuantityValid = false
            } else {
                updated.quantity = 0
                updated.isQuantityValid = false
            }
        case 2:
            if let val = Decimal(string: text) {
                updated.unitPrice = val
                updated.isUnitPriceValid = true
            } else if text.isEmpty {
                updated.unitPrice = 0
                updated.isUnitPriceValid = false
            } else {
                updated.unitPrice = 0
                updated.isUnitPriceValid = false
            }
        case 3:
            if let val = Decimal(string: text) {
                updated.discount = val
                updated.isDiscountValid = true
            } else if text.isEmpty {
                updated.discount = 0
                updated.isDiscountValid = false
            } else {
                updated.discount = 0
                updated.isDiscountValid = false
            }
        case 4:
            if let val = Decimal(string: text) {
                updated.tax = val
                updated.isTaxValid = true
            } else if text.isEmpty {
                updated.tax = 0
                updated.isTaxValid = false
            } else {
                updated.tax = 0
                updated.isTaxValid = false
            }
        default:
            break
        }
        model = updated
        delegate?.lineCell(self, didUpdate: updated)
    }

    @objc private func removeTapped() {
        delegate?.lineCellRequestedRemoval(self)
    }

    // Expose index via property for delegate use
    var getIndex: Int { return index }
}

// MARK: - MakeSaleViewController

public final class MakeSaleViewController: UIViewController {

    private let productsRepo: ProductsRepo
    private let ordersRepo: OrdersRepo
    private let fillEntity: FillEntity
    private let kpiUpdate: ((Any) -> Void)?

    private let tableView = UITableView()
    private let addLineButton = UIButton(type: .system)
    private let customerNameField = UITextField()
    private let submitButton = UIButton(type: .system)
    private let statusLabel = UILabel()

    private var lineItems: [SaleLineModel] = []

    init(productsRepo: ProductsRepo,
         ordersRepo: OrdersRepo,
         fillEntity: FillEntity,
         kpiUpdate: ((Any) -> Void)? = nil) {
        self.productsRepo = productsRepo
        self.ordersRepo = ordersRepo
        self.fillEntity = fillEntity
        self.kpiUpdate = kpiUpdate
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = localized("MAKE_SALE_TITLE")
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        // Customer field
        customerNameField.placeholder = localized("CUSTOMER_NAME_PLACEHOLDER")
        customerNameField.borderStyle = .roundedRect
        customerNameField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(customerNameField)

        // Add line button
        addLineButton.setTitle(localized("ADD_LINE_BUTTON"), for: .normal)
        addLineButton.addTarget(self, action: #selector(addLine), for: .touchUpInside)
        addLineButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(addLineButton)

        // Submit button
        submitButton.setTitle(localized("SUBMIT_SALE_BUTTON"), for: .normal)
        submitButton.addTarget(self, action: #selector(submitSale), for: .touchUpInside)
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(submitButton)

        // Status label
        statusLabel.numberOfLines = 0
        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        // Table view
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(SaleLineItemCell.self, forCellReuseIdentifier: "SaleLineItemCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        // Constraints
        NSLayoutConstraint.activate([
            customerNameField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            customerNameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            customerNameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),

            addLineButton.topAnchor.constraint(equalTo: customerNameField.bottomAnchor, constant: 12),
            addLineButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),

            submitButton.centerYAnchor.constraint(equalTo: addLineButton.centerYAnchor),
            submitButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),

            tableView.topAnchor.constraint(equalTo: addLineButton.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            tableView.bottomAnchor.constraint(equalTo: statusLabel.topAnchor, constant: -8),

            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            statusLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            statusLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 40)
        ])
    }

    @objc private func addLine() {
        let newLine = SaleLineModel(productId: "", productName: "", quantity: 1, unitPrice: 0, discount: 0, tax: 0)
        lineItems.append(newLine)
        tableView.insertRows(at: [IndexPath(row: lineItems.count - 1, section: 0)], with: .automatic)
    }

    @objc private func submitSale() {
        view.endEditing(true)
        guard !lineItems.isEmpty else {
            showAlert(title: localized("ERROR"), message: localized("AT_LEAST_ONE_LINE_REQUIRED"))
            return
        }

        // Validate lines
        for (idx, line) in lineItems.enumerated() {
            if line.productId.trimmingCharacters(in: .whitespaces).isEmpty {
                showAlert(title: localized("ERROR"), message: localized("SELECT_PRODUCT_FOR_LINE").replacingOccurrences(of: "{LINE}", with: "\(idx + 1)"))
                return
            }
            if line.quantity <= 0 || !line.isQuantityValid {
                showAlert(title: localized("ERROR"), message: localized("INVALID_QUANTITY_FOR_LINE").replacingOccurrences(of: "{LINE}", with: "\(idx + 1)"))
                return
            }
            if !line.isUnitPriceValid || !line.isDiscountValid || !line.isTaxValid {
                showAlert(title: localized("ERROR"), message: localized("INVALID_NUMBER_FOR_LINE").replacingOccurrences(of: "{LINE}", with: "\(idx + 1)"))
                return
            }
        }

        // Stock validation
        for line in lineItems {
            let hasStock = productsRepo.hasStock(productId: line.productId, quantity: line.quantity)
            if !hasStock {
                let productName = line.productName.isEmpty ? line.productId : line.productName
                let msg = localized("INSUFFICIENT_STOCK").replacingOccurrences(of: "{PRODUCT}", with: productName)
                showAlert(title: localized("ERROR"), message: msg)
                return
            }
        }

        // Map to domain order
        let orderLines = lineItems.map { fillEntity.mapOrderLine(from: $0) }
        let customerName = customerNameField.text
        let order = fillEntity.mapOrder(lines: orderLines, customerName: customerName)

        // Persist and deduct stock with transactional boundary
        var createdOrder: Order?
        do {
            createdOrder = try ordersRepo.createOrder(order)
            // Deduct stock for all lines atomically-ish
            for line in lineItems {
                try productsRepo.deductStock(productId: line.productId, quantity: line.quantity)
            }
            try ordersRepo.recordSale(createdOrder!)
            kpiUpdate?(createdOrder!)
            showAlert(title: localized("SUCCESS"), message: localized("SALE_COMPLETED"), completion: { [weak self] in
                self?.resetAfterSuccess()
            })
        } catch {
            // Attempt rollback if possible
            if let ord = createdOrder {
                do {
                    try ordersRepo.cancelOrder(ord)
                } catch {
                    // ignore rollback failure
                }
            }
            showAlert(title: localized("ERROR"), message: localized("SALE_FAILED").appending(": ").appending(error.localizedDescription))
        }
    }

    private func resetAfterSuccess() {
        lineItems.removeAll()
        tableView.reloadData()
        customerNameField.text = ""
        statusLabel.text = ""
    }

    private func presentProductPicker(for index: Int) {
        let products = productsRepo.availableProducts()
        let alert = UIAlertController(title: localized("SELECT_PRODUCT"), message: nil, preferredStyle: .actionSheet)
        for product in products {
            let action = UIAlertAction(title: product.name, style: .default) { [weak self] _ in
                guard let self = self else { return }
                self.lineItems[index].productId = product.id
                self.lineItems[index].productName = product.name
                if let cell = self.tableView.cellForRow(at: IndexPath(row: index, section: 0)) as? SaleLineItemCell {
                    cell.update(with: self.lineItems[index])
                }
            }
            alert.addAction(action)
        }
        alert.addAction(UIAlertAction(title: localized("CANCEL"), style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    private func localized(_ key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }

    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: localized("OK"), style: .default, handler: { _ in completion?() }))
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate

extension MakeSaleViewController: UITableViewDataSource, UITableViewDelegate, SaleLineCellDelegate {
    func lineCellProductTapped(_ cell: SaleLineItemCell) {
        presentProductPicker(for: cell.index)
    }

    func lineCell(_ cell: SaleLineItemCell, didUpdate model: SaleLineModel) {
        let idx = cell.index
        if idx < lineItems.count {
            lineItems[idx] = model
        }
    }

    func lineCellRequestedRemoval(_ cell: SaleLineItemCell) {
        let idx = cell.index
        guard idx >= 0 && idx < lineItems.count else { return }
        lineItems.remove(at: idx)
        tableView.reloadData()
    }

    // MARK: - Data Source

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return lineItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "SaleLineItemCell", for: indexPath) as? SaleLineItemCell else {
            return UITableViewCell()
        }
        cell.delegate = self
        cell.index = indexPath.row
        cell.configure(with: lineItems[indexPath.row], index: indexPath.row)
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
}