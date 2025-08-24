import UIKit

public enum FormAddProductColumnKey: String, CaseIterable {
    case pID
    case pTag
    case pName
    case pCategory
    case pPrice
    case pStock
    case pSKU
    case pSupplier
    case pDate
    case pRating
    case pColor
    case pSize
    case pWeight
    case pBarcode
}

public struct FormAddProductColumnDefinition {
    public let key: FormAddProductColumnKey
    public let title: String?
    public let isVisible: Bool
    public let placeholder: String?
    public let initialValue: String?
    public init(key: FormAddProductColumnKey,
                title: String? = nil,
                isVisible: Bool = true,
                placeholder: String? = nil,
                initialValue: String? = nil) {
        self.key = key
        self.title = title
        self.isVisible = isVisible
        self.placeholder = placeholder
        self.initialValue = initialValue
    }
}

public class FormAddProductColumnView: UIView {
    public let key: FormAddProductColumnKey
    public let headerLabel: UILabel
    public let editorTextField: UITextField
    public var showsHeader: Bool {
        get { !headerLabel.isHidden }
        set { headerLabel.isHidden = !newValue }
    }

    public init(key: FormAddProductColumnKey, width: CGFloat) {
        self.key = key
        self.headerLabel = UILabel()
        self.editorTextField = UITextField()
        super.init(frame: .zero)
        self.translatesAutoresizingMaskIntoConstraints = false
        setupUI(width: width)
    }

    required init?(coder: NSCoder) {
        self.key = .pID
        self.headerLabel = UILabel()
        self.editorTextField = UITextField()
        super.init(coder: coder)
        setupUI(width: 140)
    }

    private func setupUI(width: CGFloat) {
        self.widthAnchor.constraint(equalToConstant: width).isActive = true

        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        editorTextField.translatesAutoresizingMaskIntoConstraints = false
        editorTextField.borderStyle = .roundedRect

        addSubview(headerLabel)
        addSubview(editorTextField)

        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: self.topAnchor, constant: 8),
            headerLabel.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 6),
            headerLabel.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -6),

            editorTextField.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 6),
            editorTextField.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 6),
            editorTextField.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -6),
            editorTextField.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -8),
            editorTextField.heightAnchor.constraint(equalToConstant: 34)
        ])

        headerLabel.textAlignment = .center
        headerLabel.font = UIFont.systemFont(ofSize: 12)
        editorTextField.font = UIFont.systemFont(ofSize: 14)

        headerLabel.numberOfLines = 0
        headerLabel.lineBreakMode = .byWordWrapping

        headerLabel.isAccessibilityElement = true
        editorTextField.isAccessibilityElement = true
        headerLabel.accessibilityLabel = FormAddProductColumnView.headerTitle(for: key)
        editorTextField.accessibilityLabel = "\(FormAddProductColumnView.headerTitle(for: key)) editor"

        // Default: show header, can be toggled by showsHeader
        headerLabel.isHidden = false
    }

    public func configure(title: String, placeholder: String?, value: String?, visible: Bool) {
        headerLabel.text = title
        editorTextField.placeholder = placeholder
        editorTextField.text = value
        self.isHidden = !visible
        headerLabel.accessibilityLabel = title
        editorTextField.accessibilityLabel = "\(title) editor"
    }

    public func setValue(_ value: String?) {
        editorTextField.text = value
    }

    public func currentValue() -> String? {
        editorTextField.text
    }

    public var isVisible: Bool {
        get { !self.isHidden }
        set { self.isHidden = !newValue }
    }

    public static func headerTitle(for key: FormAddProductColumnKey) -> String {
        switch key {
        case .pID: return NSLocalizedString("Product ID", comment: "")
        case .pTag: return NSLocalizedString("Tag", comment: "")
        case .pName: return NSLocalizedString("Name", comment: "")
        case .pCategory: return NSLocalizedString("Category", comment: "")
        case .pPrice: return NSLocalizedString("Price", comment: "")
        case .pStock: return NSLocalizedString("Stock", comment: "")
        case .pSKU: return NSLocalizedString("SKU", comment: "")
        case .pSupplier: return NSLocalizedString("Supplier", comment: "")
        case .pDate: return NSLocalizedString("Date Added", comment: "")
        case .pRating: return NSLocalizedString("Rating", comment: "")
        case .pColor: return NSLocalizedString("Color", comment: "")
        case .pSize: return NSLocalizedString("Size", comment: "")
        case .pWeight: return NSLocalizedString("Weight", comment: "")
        case .pBarcode: return NSLocalizedString("Barcode", comment: "")
        }
    }
}

public class FormAddProductGridView: UIView, UIScrollViewDelegate {
    private let scrollView: UIScrollView
    private let contentView: UIView
    private let headerScrollView: UIScrollView
    private let headerStackView: UIStackView
    private let gridContainerStackView: UIStackView

    private var columnViews: [FormAddProductColumnView] = []
    private var columnWidthConstraints: [NSLayoutConstraint] = []
    private var headerWidthConstraints: [NSLayoutConstraint] = []
    private var visibleIndices: [Int] = []

    private var definitions: [FormAddProductColumnDefinition] = []

    public var onValueChanged: (([FormAddProductColumnKey: String?]) -> Void)?

    private let cellBaseWidth: CGFloat = 120.0
    private let cellSpacing: CGFloat = 8.0

    public override init(frame: CGRect) {
        scrollView = UIScrollView()
        contentView = UIView()
        headerScrollView = UIScrollView()
        headerStackView = UIStackView()
        gridContainerStackView = UIStackView()
        super.init(frame: frame)
        setupUI()
        ensureColumns()
    }

    required init?(coder: NSCoder) {
        scrollView = UIScrollView()
        contentView = UIView()
        headerScrollView = UIScrollView()
        headerStackView = UIStackView()
        gridContainerStackView = UIStackView()
        super.init(coder: coder)
        setupUI()
        ensureColumns()
    }

    private func setupUI() {
        self.translatesAutoresizingMaskIntoConstraints = false

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        headerScrollView.translatesAutoresizingMaskIntoConstraints = false
        headerStackView.translatesAutoresizingMaskIntoConstraints = false
        gridContainerStackView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(headerScrollView)
        headerScrollView.addSubview(headerStackView)

        contentView.addSubview(gridContainerStackView)

        headerStackView.axis = .horizontal
        headerStackView.alignment = .fill
        headerStackView.distribution = .fill
        headerStackView.spacing = cellSpacing

        gridContainerStackView.axis = .vertical
        gridContainerStackView.alignment = .fill
        gridContainerStackView.distribution = .fill
        gridContainerStackView.spacing = 8

        headerScrollView.showsHorizontalScrollIndicator = true
        headerScrollView.alwaysBounceHorizontal = true

        NSLayoutConstraint.activate([
            // ScrollView fills the host
            scrollView.topAnchor.constraint(equalTo: self.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: self.trailingAnchor),

            // ContentView inside scrollView
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            // Header scroll view
            headerScrollView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            headerScrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            headerScrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            headerScrollView.heightAnchor.constraint(equalToConstant: 40),

            headerStackView.topAnchor.constraint(equalTo: headerScrollView.topAnchor),
            headerStackView.bottomAnchor.constraint(equalTo: headerScrollView.bottomAnchor),
            headerStackView.leadingAnchor.constraint(equalTo: headerScrollView.contentLayoutGuide.leadingAnchor),
            headerStackView.trailingAnchor.constraint(equalTo: headerScrollView.contentLayoutGuide.trailingAnchor),

            // Grid container
            gridContainerStackView.topAnchor.constraint(equalTo: headerScrollView.bottomAnchor, constant: 8),
            gridContainerStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            gridContainerStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            gridContainerStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    private func ensureColumns() {
        if columnViews.isEmpty {
            for keyIndex in FormAddProductColumnKey.allCases.indices {
                let key = FormAddProductColumnKey.allCases[keyIndex]
                let columnView = FormAddProductColumnView(key: key, width: cellBaseWidth)
                columnView.isHidden = false
                columnView.showsHeader = false
                columnView.tag = keyIndex
                columnViews.append(columnView)
            }
        }
    }

    public func configureColumns(_ definitions: [FormAddProductColumnDefinition]) {
        // Save definitions and refresh
        self.definitions = definitions
        var dict: [FormAddProductColumnKey: FormAddProductColumnDefinition] = [:]
        definitions.forEach { dict[$0.key] = $0 }

        for (index, key) in FormAddProductColumnKey.allCases.enumerated() {
            let columnView = columnViews[index]
            let def = dict[key] ?? FormAddProductColumnDefinition(key: key, title: nil, isVisible: true, placeholder: nil, initialValue: nil)
            let title = def.title ?? FormAddProductColumnView.headerTitle(for: key)
            columnView.configure(title: title,
                               placeholder: def.placeholder,
                               value: def.initialValue,
                               visible: def.isVisible)
            // Setup accessibility
            columnView.headerLabel.accessibilityLabel = title
            columnView.editorTextField.accessibilityLabel = "\(title) editor"
            // Tag is already set to index
        }

        // Rebuild header and grid layout
        rebuildLayout()
    }

    private func rebuildLayout() {
        // Determine visible indices
        visibleIndices = []
        for (idx, def) in FormAddProductColumnKey.allCases.enumerated().map({ $0 }) {
            // We need definitions to know visibility; if not provided, default to visible
            let def = definitions.first(where: { $0.key == FormAddProductColumnKey.allCases[idx] }) ?? FormAddProductColumnDefinition(key: FormAddProductColumnKey.allCases[idx], isVisible: true, placeholder: nil, initialValue: nil)
            if def.isVisible {
                visibleIndices.append(idx)
            }
        }

        // Clear header
        for v in headerStackView.arrangedSubviews {
            headerStackView.removeArrangedSubview(v)
            v.removeFromSuperview()
        }
        headerWidthConstraints.forEach { $0.isActive = false }
        headerWidthConstraints.removeAll()

        // Compute a simple fixed cell width for headers/grids
        // We allow horizontal scrolling for headers if needed by using headerScrollView
        let perRow = max(1, min(14, Int((self.bounds.width - 16) / max(1.0, cellBaseWidth))))
        let cellWidth = cellBaseWidth

        // Build header labels for all visible columns
        for keyIndex in visibleIndices {
            let key = FormAddProductColumnKey.allCases[keyIndex]
            let headerLabel = UILabel()
            headerLabel.text = FormAddProductColumnView.headerTitle(for: key)
            headerLabel.font = UIFont.systemFont(ofSize: 12)
            headerLabel.textAlignment = .center
            headerLabel.numberOfLines = 2
            headerLabel.adjustsFontSizeToFitWidth = true
            headerLabel.minimumScaleFactor = 0.6
            headerLabel.translatesAutoresizingMaskIntoConstraints = false
            headerLabel.isAccessibilityElement = true
            headerLabel.accessibilityLabel = FormAddProductColumnView.headerTitle(for: key)

            headerStackView.addArrangedSubview(headerLabel)
            // Width constraint for header label
            let w = headerLabel.widthAnchor.constraint(equalToConstant: cellWidth)
            w.isActive = true
            headerWidthConstraints.append(w)
        }

        // Layout grid: clear previous grid rows
        gridContainerStackView.arrangedSubviews.forEach { gridContainerStackView.removeArrangedSubview($0); $0.removeFromSuperview() }
        columnWidthConstraints.forEach { $0.isActive = false }
        columnWidthConstraints.removeAll()

        // Build grid rows
        var rowStack: UIStackView? = nil
        var itemsInRow = 0
        var currentRowIndex = 0
        gridContainerStackView.spacing = 8

        for i in 0..<visibleIndices.count {
            if itemsInRow == 0 {
                rowStack = UIStackView()
                rowStack?.axis = .horizontal
                rowStack?.alignment = .fill
                rowStack?.distribution = .fillEqually
                rowStack?.spacing = cellSpacing
                if let rs = rowStack {
                    gridContainerStackView.addArrangedSubview(rs)
                }
            }

            let idx = visibleIndices[i]
            let columnView = columnViews[idx]
            // Ensure the column view has fixed width for this row
            let widthConstraint = columnView.widthAnchor.constraint(equalToConstant: cellWidth)
            widthConstraint.isActive = true
            columnWidthConstraints.append(widthConstraint)

            // Let user edit
            if columnView.editorTextField.allTargets.isEmpty {
                columnView.editorTextField.addTarget(self, action: #selector(handleTextChanged(_:)), for: .editingChanged)
            }
            // Add to row
            rowStack?.addArrangedSubview(columnView)

            itemsInRow += 1
            if itemsInRow >= perRow {
                itemsInRow = 0
                currentRowIndex += 1
                rowStack = nil
            }
        }

        // If there are no visible items, ensure at least an empty row for layout
        if visibleIndices.isEmpty {
            let emptyRow = UIStackView()
            emptyRow.axis = .horizontal
            emptyRow.alignment = .fill
            emptyRow.distribution = .fillEqually
            emptyRow.spacing = cellSpacing
            gridContainerStackView.addArrangedSubview(emptyRow)
        }

        // Update accessibility for editors
        // No further changes; currentState will read from editors when needed
    }

    public func currentState() -> [FormAddProductColumnKey: String?] {
        var result: [FormAddProductColumnKey: String?] = [:]
        for (idx, columnView) in columnViews.enumerated() {
            guard !columnView.isHidden else { continue }
            // For hidden or non-visible entries, skip
            if !visibleIndices.contains(idx) { continue }
            result[columnView.key] = columnView.currentValue()
        }
        return result
    }

    @objc private func handleTextChanged(_ sender: UITextField) {
        // Propagate changes
        let state = currentState()
        onValueChanged?(state)
    }

    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Intentionally left blank for potential header synchronization
    }

    public func refresh() {
        rebuildLayout()
    }

    public func updateDefinitions(_ definitions: [FormAddProductColumnDefinition]) {
        configureColumns(definitions)
    }
}