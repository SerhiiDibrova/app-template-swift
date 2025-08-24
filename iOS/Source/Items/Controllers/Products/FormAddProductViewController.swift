package FormAddProduct
import UIKit
import Foundation

// MARK: - Domain Models

struct Product {
    var id: String?
    var tag: String?
    var name: String?
    var brandName: String?
    var status: String?
    var msrp: String?
    var pricePerUnit: String?
    var quantityPerUnit: String?
    var discountRate: String?
    var unitStock: String?
    var size: String?
    var color: String?
    var weight: String?
    var disc: String?
}

// MARK: - Mapper

struct FillEntityMapper {
    static func map(from grid: FormAddProductGridView) -> Product {
        return Product(
            id: grid.textAt(index: 0),
            tag: grid.textAt(index: 1),
            name: grid.textAt(index: 2),
            brandName: grid.textAt(index: 3),
            status: grid.textAt(index: 4),
            msrp: grid.textAt(index: 5),
            pricePerUnit: grid.textAt(index: 6),
            quantityPerUnit: grid.textAt(index: 7),
            discountRate: grid.textAt(index: 8),
            unitStock: grid.textAt(index: 9),
            size: grid.textAt(index: 10),
            color: grid.textAt(index: 11),
            weight: grid.textAt(index: 12),
            disc: grid.textAt(index: 13)
        )
    }
}

// MARK: - View Model

class FormAddProductViewModel {
    var product: Product = Product()
    
    func bind(grid: FormAddProductGridView) {
        grid.onTextChanged = { [weak self] index in
            guard let self = self else { return }
            self.product = FillEntityMapper.map(from: grid)
        }
    }
}

// MARK: - Grid View

class FormAddProductGridView: UIView {
    static let columnCount = 14
    private var headerLabels: [UILabel] = []
    private var textFields: [UITextField] = []
    
    private var visibilityFlags: [Bool] = Array(repeating: true, count: FormAddProductGridView.columnCount)
    
    // Headers for display
    private var headers: [String] = []
    
    // Callback for simple data binding trigger
    var onTextChanged: ((Int) -> Void)?
    
    init(frame: CGRect, headers: [String], visibility: [Bool] = []) {
        self.headers = headers
        if !visibility.isEmpty && visibility.count == FormAddProductGridView.columnCount {
            self.visibilityFlags = visibility
        }
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func localizedHeader(for index: Int, defaultValue: String) -> String {
        let key = "FormAddProduct_Header_\(index)"
        return NSLocalizedString(key, value: defaultValue, comment: "Header for grid column \(index)")
    }
    
    private func headerForIndex(_ index: Int) -> String {
        if index < headers.count {
            return headers[index]
        }
        return "Col \(index + 1)"
    }
    
    private func setupUI() {
        // Clear
        self.subviews.forEach { $0.removeFromSuperview() }
        headerLabels.removeAll()
        textFields.removeAll()
        
        // Stack container
        let mainStack = UIStackView()
        mainStack.axis = .vertical
        mainStack.alignment = .fill
        mainStack.distribution = .fill
        mainStack.spacing = 6
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(mainStack)
        
        // Header row
        let headerStack = UIStackView()
        headerStack.axis = .horizontal
        headerStack.alignment = .fill
        headerStack.distribution = .fillEqually
        headerStack.spacing = 4
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(headerStack)
        
        for i in 0..<FormAddProductGridView.columnCount {
            let label = UILabel()
            label.textAlignment = .center
            label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
            let title = headerForIndex(i)
            label.text = localizedHeader(for: i, defaultValue: title)
            headerStack.addArrangedSubview(label)
            headerLabels.append(label)
        }
        
        // Data row with text fields
        let fieldStack = UIStackView()
        fieldStack.axis = .horizontal
        fieldStack.alignment = .fill
        fieldStack.distribution = .fillEqually
        fieldStack.spacing = 4
        fieldStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(fieldStack)
        
        for i in 0..<FormAddProductGridView.columnCount {
            let tf = UITextField()
            tf.borderStyle = .roundedRect
            tf.font = UIFont.systemFont(ofSize: 14)
            tf.autocapitalizationType = .words
            tf.tag = i
            tf.addTarget(self, action: #selector(textChanged(_:)), for: .editingChanged)
            textFields.append(tf)
            fieldStack.addArrangedSubview(tf)
        }
        
        // Apply initial visibility
        applyVisibility()
        
        // Constraints
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: topAnchor),
            mainStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            mainStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            mainStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    @objc private func textChanged(_ sender: UITextField) {
        onTextChanged?(sender.tag)
    }
    
    func textAt(index: Int) -> String? {
        guard index >= 0 && index < textFields.count else { return nil }
        return textFields[index].text
    }
    
    func setText(_ text: String?, at index: Int) {
        guard index >= 0 && index < textFields.count else { return }
        textFields[index].text = text
    }
    
    func bind(to viewModel: FormAddProductViewModel) {
        // Optional binding for future direct updates
        viewModel.bind(grid: self)
    }
    
    func applyVisibility(_ visibility: [Bool]? = nil) {
        if let vis = visibility {
            visibilityFlags = vis
        }
        for i in 0..<FormAddProductGridView.columnCount {
            let isVisible = (i < visibilityFlags.count) ? visibilityFlags[i] : true
            headerLabels[i].isHidden = !isVisible
            textFields[i].isHidden = !isVisible
        }
    }
}

// MARK: - Resource Loading

struct Point: Codable {
    let x: CGFloat
    let y: CGFloat
}

extension Point {
    func toCGPoint() -> CGPoint { CGPoint(x: self.x, y: self.y) }
}

struct FormAddProductConfig: Codable {
    let TrayHeight: CGFloat?
    let guna2DragControl1_TrayLocation: Point?
    let guna2ElipseAddProducts_TrayLocation: Point?
    let pID_UserAddedColumn: Bool?
    let pTag_UserAddedColumn: Bool?
    let pName_UserAddedColumn: Bool?
    let pBrandName_UserAddedColumn: Bool?
    let pStatus_UserAddedColumn: Bool?
    let pMSRP_UserAddedColumn: Bool?
    let pPricePerUnit_UserAddedColumn: Bool?
    let pQuantityPerUnit_UserAddedColumn: Bool?
    let pDiscountRate_UserAddedColumn: Bool?
    let pUnitStock_UserAddedColumn: Bool?
    let pSize_UserAddedColumn: Bool?
    let pColor_UserAddedColumn: Bool?
    let pWeight_UserAddedColumn: Bool?
    let pDisc_UserAddedColumn: Bool?
    
    enum CodingKeys: String, CodingKey {
        case TrayHeight
        case guna2DragControl1_TrayLocation = "guna2DragControl1.TrayLocation"
        case guna2ElipseAddProducts_TrayLocation = "guna2ElipseAddProducts.TrayLocation"
        case pID_UserAddedColumn = "pID.UserAddedColumn"
        case pTag_UserAddedColumn = "pTag.UserAddedColumn"
        case pName_UserAddedColumn = "pName.UserAddedColumn"
        case pBrandName_UserAddedColumn = "pBrandName.UserAddedColumn"
        case pStatus_UserAddedColumn = "pStatus.UserAddedColumn"
        case pMSRP_UserAddedColumn = "pMSRP.UserAddedColumn"
        case pPricePerUnit_UserAddedColumn = "pPricePerUnit.UserAddedColumn"
        case pQuantityPerUnit_UserAddedColumn = "pQuantityPerUnit.UserAddedColumn"
        case pDiscountRate_UserAddedColumn = "pDiscountRate.UserAddedColumn"
        case pUnitStock_UserAddedColumn = "pUnitStock.UserAddedColumn"
        case pSize_UserAddedColumn = "pSize.UserAddedColumn"
        case pColor_UserAddedColumn = "pColor.UserAddedColumn"
        case pWeight_UserAddedColumn = "pWeight.UserAddedColumn"
        case pDisc_UserAddedColumn = "pDisc.UserAddedColumn"
    }
}

struct FormAddProductResources {
    let trayHeight: CGFloat
    let dragLocation: CGPoint
    let ellipseLocation: CGPoint
    let columnVisibility: [String: Bool]
}

class ResourceLoader {
    static func loadFormAddProductResources() -> FormAddProductResources? {
        guard let url = Bundle.main.url(forResource: "FormAddProduct.config", withExtension: "json") else {
            return nil
        }
        do {
            let data = try Data(contentsOf: url)
            let config = try JSONDecoder().decode(FormAddProductConfig.self, from: data)
            
            // Build visibility for 14 columns in fixed order
            let keys = [
                "pID.UserAddedColumn",
                "pTag.UserAddedColumn",
                "pName.UserAddedColumn",
                "pBrandName.UserAddedColumn",
                "pStatus.UserAddedColumn",
                "pMSRP.UserAddedColumn",
                "pPricePerUnit.UserAddedColumn",
                "pQuantityPerUnit.UserAddedColumn",
                "pDiscountRate.UserAddedColumn",
                "pUnitStock.UserAddedColumn",
                "pSize.UserAddedColumn",
                "pColor.UserAddedColumn",
                "pWeight.UserAddedColumn",
                "pDisc.UserAddedColumn"
            ]
            var visibility: [String: Bool] = [:]
            for key in keys {
                switch key {
                case "pID.UserAddedColumn":
                    visibility[key] = config.pID_UserAddedColumn ?? true
                case "pTag.UserAddedColumn":
                    visibility[key] = config.pTag_UserAddedColumn ?? true
                case "pName.UserAddedColumn":
                    visibility[key] = config.pName_UserAddedColumn ?? true
                case "pBrandName.UserAddedColumn":
                    visibility[key] = config.pBrandName_UserAddedColumn ?? true
                case "pStatus.UserAddedColumn":
                    visibility[key] = config.pStatus_UserAddedColumn ?? true
                case "pMSRP.UserAddedColumn":
                    visibility[key] = config.pMSRP_UserAddedColumn ?? true
                case "pPricePerUnit.UserAddedColumn":
                    visibility[key] = config.pPricePerUnit_UserAddedColumn ?? true
                case "pQuantityPerUnit.UserAddedColumn":
                    visibility[key] = config.pQuantityPerUnit_UserAddedColumn ?? true
                case "pDiscountRate.UserAddedColumn":
                    visibility[key] = config.pDiscountRate_UserAddedColumn ?? true
                case "pUnitStock.UserAddedColumn":
                    visibility[key] = config.pUnitStock_UserAddedColumn ?? true
                case "pSize.UserAddedColumn":
                    visibility[key] = config.pSize_UserAddedColumn ?? true
                case "pColor.UserAddedColumn":
                    visibility[key] = config.pColor_UserAddedColumn ?? true
                case "pWeight.UserAddedColumn":
                    visibility[key] = config.pWeight_UserAddedColumn ?? true
                case "pDisc.UserAddedColumn":
                    visibility[key] = config.pDisc_UserAddedColumn ?? true
                default:
                    visibility[key] = true
                }
            }
            
            let trayHeight = config.TrayHeight ?? 61.0
            let dragLocation = config.guna2DragControl1_TrayLocation?.toCGPoint() ?? CGPoint(x: 0, y: 0)
            let ellipseLocation = config.guna2ElipseAddProducts_TrayLocation?.toCGPoint() ?? CGPoint(x: 0, y: 0)
            return FormAddProductResources(trayHeight: trayHeight, dragLocation: dragLocation, ellipseLocation: ellipseLocation, columnVisibility: visibility)
        } catch {
            return nil
        }
    }
}

// MARK: - Controller

protocol FormAddProductHost: AnyObject {
    func persistProduct(_ product: Product)
}

class FormAddProductViewController: UIViewController {
    weak var host: FormAddProductHost?
    
    private let viewModel = FormAddProductViewModel()
    private var gridView: FormAddProductGridView?
    private let trayView = UIView()
    private let containerView = UIView()
    private var panGesture: UIPanGestureRecognizer?
    
    private var headers: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupRootView()
        setupHeaders()
        
        // Resource-driven initialization
        if let resources = ResourceLoader.loadFormAddProductResources() {
            applyTrayHeight(resources.trayHeight)
            attachDragGesture(to: trayView)
            applyRoundedStyling(at: resources.dragLocation, ellipse: resources.ellipseLocation)
            let visibility = visibilityArray(from: resources.columnVisibility)
            buildGrid(headers: headers, visibility: visibility)
        } else {
            // Safe defaults
            applyTrayHeight(61.0)
            attachDragGesture(to: trayView)
            applyRoundedStyling(at: CGPoint.zero, ellipse: CGPoint.zero)
            let visibility = Array(repeating: true, count: FormAddProductGridView.columnCount)
            buildGrid(headers: headers, visibility: visibility)
        }
        
        gridView?.bind(to: viewModel)
    }
    
    // MARK: - Setup
    
    private func setupRootView() {
        view.backgroundColor = .systemBackground
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .secondarySystemBackground
        containerView.layer.cornerRadius = 12
        containerView.layer.masksToBounds = true
        view.addSubview(containerView)
        
        trayView.translatesAutoresizingMaskIntoConstraints = false
        trayView.backgroundColor = .systemGray5
        containerView.addSubview(trayView)
        
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            containerView.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            containerView.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16)
        ])
        
        // Tray height will be adjusted after resource load
        trayView.heightAnchor.constraint(equalToConstant: 60).isActive = true
        
        // Placeholder grid holder will fill below tray
        // Add Save button
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .done, target: self, action: #selector(saveTapped))
    }
    
    private func setupHeaders() {
        // Build default header titles; localization will apply per index
        headers = (0..<FormAddProductGridView.columnCount).map { idx in
            headerTitleForIndex(idx)
        }
    }
    
    private func headerTitleForIndex(_ index: Int) -> String {
        let defaults = ["ID","Tag","Name","Brand Name","Status","MSRP","Price Per Unit","Quantity Per Unit","Discount Rate","Unit Stock","Size","Color","Weight","Discount"]
        let key = "FormAddProduct_Header_\(index)"
        return NSLocalizedString(key, value: defaults[index], comment: "Header for grid column \(index)")
    }
    
    private func applyTrayHeight(_ height: CGFloat) {
        // Ensure tray height constraint exists or create a new one
        if let const = trayView.constraints.first(where: { $0.firstAttribute == .height }) {
            const.constant = height
        } else {
            trayView.heightAnchor.constraint(equalToConstant: height).isActive = true
        }
        view.layoutIfNeeded()
    }
    
    private func attachDragGesture(to view: UIView) {
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        if let pan = panGesture {
            view.addGestureRecognizer(pan)
        }
    }
    
    private func applyRoundedStyling(at dragLocation: CGPoint, ellipse: CGPoint) {
        // Apply rounded corners and subtle styling
        containerView.layer.cornerRadius = 14
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.08
        containerView.layer.shadowRadius = 6
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
    }
    
    private func buildGrid(headers: [String], visibility: [Bool]) {
        let gridHeight: CGFloat = 180
        let gridFrame = CGRect(x: 0, y: 0, width: view.bounds.width - 32, height: gridHeight)
        let grid = FormAddProductGridView(frame: gridFrame, headers: headers, visibility: visibility)
        grid.translatesAutoresizingMaskIntoConstraints = false
        grid.backgroundColor = .clear
        containerView.addSubview(grid)
        
        NSLayoutConstraint.activate([
            grid.topAnchor.constraint(equalTo: trayView.bottomAnchor, constant: 8),
            grid.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            grid.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            grid.heightAnchor.constraint(equalToConstant: gridHeight)
        ])
        
        gridView = grid
    }
    
    private func visibilityArray(from dict: [String: Bool]) -> [Bool] {
        let keysOrder = [
            "pID.UserAddedColumn",
            "pTag.UserAddedColumn",
            "pName.UserAddedColumn",
            "pBrandName.UserAddedColumn",
            "pStatus.UserAddedColumn",
            "pMSRP.UserAddedColumn",
            "pPricePerUnit.UserAddedColumn",
            "pQuantityPerUnit.UserAddedColumn",
            "pDiscountRate.UserAddedColumn",
            "pUnitStock.UserAddedColumn",
            "pSize.UserAddedColumn",
            "pColor.UserAddedColumn",
            "pWeight.UserAddedColumn",
            "pDisc.UserAddedColumn"
        ]
        var arr: [Bool] = []
        for key in keysOrder {
            arr.append(dict[key] ?? true)
        }
        return arr
    }
    
    // MARK: - Drag Handling
    
    @objc private func handlePan(_ pan: UIPanGestureRecognizer) {
        guard let hostView = self.view.superview else { return }
        let translation = pan.translation(in: hostView)
        if pan.state == .began || pan.state == .changed {
            if let currentCenter = self.view.superview?.center {
                let newCenter = CGPoint(x: currentCenter.x + translation.x, y: currentCenter.y + translation.y)
                self.view.center = newCenter
                pan.setTranslation(.zero, in: hostView)
            }
        } else if pan.state == .ended {
            // Optional: implement snapping or persistence of position
        }
    }
    
    // MARK: - Persistence
    
    func persistIfNeeded() {
        guard let grid = gridView else { return }
        let product = FillEntityMapper.map(from: grid)
        // Higher level host can persist
        // This method will be invoked by an explicit call (save)
        // Host can implement persistence via delegate
        // The saveTapped method triggers this through a local callback if needed
        // Here we provide a direct call pattern for compatibility with minimal host logic.
        if let hostVC = self.next as? FormAddProductHost {
            hostVC.persistProduct(product)
        }
    }
    
    @objc private func saveTapped() {
        persistIfNeeded()
    }
}

// MARK: - Endpoints

// Simple local host implementation example (optional)
// In real hosting shell, the host would pass through to domain/repositories.

class SimpleFormAddProductHost: FormAddProductHost {
    func persistProduct(_ product: Product) {
        // Placeholder for persistence flow; this would map to repository layer
        print("Persisting product: \(product)")
    }
}