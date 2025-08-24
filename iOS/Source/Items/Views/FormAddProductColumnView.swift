import UIKit

public class FormAddProductColumnView: UIView {

    public var key: String = ""

    public let textField: UITextField = UITextField()

    private let headerLabel = UILabel()

    public var isVisible: Bool {
        get { return !self.isHidden }
        set {
            self.isHidden = !newValue
            headerLabel.isHidden = !newValue
            textField.isHidden = !newValue
        }
    }

    private let stackView = UIStackView()
    private let fixedWidth: CGFloat = 120.0

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    public convenience init() {
        self.init(frame: .zero)
    }

    required public init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        headerLabel.font = UIFont.systemFont(ofSize: 12)
        headerLabel.textColor = UIColor.label
        headerLabel.numberOfLines = 1

        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .sentences

        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 6
        stackView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stackView)
        stackView.addArrangedSubview(headerLabel)
        stackView.addArrangedSubview(textField)

        NSLayoutConstraint.activate([
            self.widthAnchor.constraint(equalToConstant: fixedWidth),
            stackView.topAnchor.constraint(equalTo: self.topAnchor, constant: 8),
            stackView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -8),
            stackView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -8),
            textField.heightAnchor.constraint(equalToConstant: 36)
        ])
    }

    public func configure(withKey key: String, titleKey: String, isVisible: Bool) {
        self.key = key
        headerLabel.text = NSLocalizedString(titleKey, comment: "Form Add Product column header")
        self.isVisible = isVisible
        headerLabel.isAccessibilityElement = true
        headerLabel.accessibilityLabel = headerLabel.text

        let inputTemplate = NSLocalizedString("InputForFieldFormat", comment: "Accessibility label format for input field; expects the header name")
        let headerText = headerLabel.text ?? ""
        textField.isAccessibilityElement = true
        textField.accessibilityLabel = String(format: inputTemplate, headerText)
    }

    public func bind(to modelValue: String?) {
        textField.text = modelValue
    }

    public func readValue() -> String? {
        return textField.text
    }
}