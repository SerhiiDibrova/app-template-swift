import UIKit

extension Notification.Name {
    static let RuntimeProxySettingsDidChange = Notification.Name("RuntimeProxySettingsDidChange")
}

class RuntimeProxySettings {
    static let shared = RuntimeProxySettings()
    private let defaults = UserDefaults.standard

    private let kUseProxy = "RuntimeProxyUseProxy"
    private let kHost = "RuntimeProxyHost"
    private let kPort = "RuntimeProxyPort"

    var useProxy: Bool {
        get { defaults.bool(forKey: kUseProxy) }
        set { defaults.set(newValue, forKey: kUseProxy); postChange() }
    }

    var proxyHost: String? {
        get { defaults.string(forKey: kHost) }
        set { defaults.set(newValue, forKey: kHost); postChange() }
    }

    var proxyPort: Int? {
        get {
            if defaults.object(forKey: kPort) == nil { return nil }
            return defaults.integer(forKey: kPort)
        }
        set {
            if let v = newValue {
                defaults.set(v, forKey: kPort)
            } else {
                defaults.removeObject(forKey: kPort)
            }
            postChange()
        }
    }

    private init() {}

    private func postChange() {
        NotificationCenter.default.post(name: .RuntimeProxySettingsDidChange, object: nil)
    }
}

class IntegrationsSettingsViewController: UIViewController, UITextFieldDelegate {
    private let useProxyLabel = UILabel()
    private let useProxySwitch = UISwitch()

    private let hostLabel = UILabel()
    private let hostTextField = UITextField()

    private let portLabel = UILabel()
    private let portTextField = UITextField()

    private let validationLabel = UILabel()

    private let mainStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        loadSettingsIntoUI()
        updateUIForProxyState()
        updateValidationState()
        bindActions()
        NotificationCenter.default.addObserver(self, selector: #selector(handleExternalSettingsChange), name: .RuntimeProxySettingsDidChange, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadSettingsIntoUI()
        updateUIForProxyState()
        updateValidationState()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        useProxyLabel.text = "Use proxy"

        hostLabel.text = "Proxy host"
        portLabel.text = "Proxy port"

        hostTextField.borderStyle = .roundedRect
        hostTextField.placeholder = "Enter proxy host"
        hostTextField.autocapitalizationType = .none
        hostTextField.autocorrectionType = .no

        portTextField.borderStyle = .roundedRect
        portTextField.placeholder = "Enter proxy port (1-65535)"
        portTextField.keyboardType = .numberPad
        portTextField.autocapitalizationType = .none
        portTextField.autocorrectionType = .no
        portTextField.delegate = self
        portTextField.inputAccessoryView = createDoneToolbar()

        hostTextField.isEnabled = false
        portTextField.isEnabled = false

        validationLabel.textColor = .systemRed
        validationLabel.numberOfLines = 0
        validationLabel.textAlignment = .left

        mainStack.axis = .vertical
        mainStack.spacing = 16
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        let useProxyRow = UIStackView(arrangedSubviews: [useProxyLabel, useProxySwitch])
        useProxyRow.axis = .horizontal
        useProxyRow.spacing = 12
        useProxyRow.alignment = .center

        let hostRow = UIStackView(arrangedSubviews: [hostLabel, hostTextField])
        hostRow.axis = .vertical
        hostRow.spacing = 6

        let portRow = UIStackView(arrangedSubviews: [portLabel, portTextField])
        portRow.axis = .vertical
        portRow.spacing = 6

        mainStack.addArrangedSubview(useProxyRow)
        mainStack.addArrangedSubview(hostRow)
        mainStack.addArrangedSubview(portRow)
        mainStack.addArrangedSubview(validationLabel)

        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func loadSettingsIntoUI() {
        let s = RuntimeProxySettings.shared
        useProxySwitch.isOn = s.useProxy
        hostTextField.text = s.proxyHost ?? ""
        if let port = s.proxyPort {
            portTextField.text = String(port)
        } else {
            portTextField.text = ""
        }
    }

    private func bindActions() {
        useProxySwitch.addTarget(self, action: #selector(useProxyValueChanged), for: .valueChanged)
        hostTextField.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        portTextField.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }

    @objc private func handleExternalSettingsChange() {
        loadSettingsIntoUI()
        updateUIForProxyState()
        updateValidationState()
    }

    @objc private func useProxyValueChanged() {
        updateUIForProxyState()
        persistSettings()
        updateValidationState()
    }

    @objc private func textFieldChanged() {
        persistSettings()
        updateValidationState()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func updateUIForProxyState() {
        let enabled = useProxySwitch.isOn
        hostTextField.isEnabled = enabled
        portTextField.isEnabled = enabled

        let alpha: CGFloat = enabled ? 1.0 : 0.6
        hostLabel.alpha = alpha
        portLabel.alpha = alpha
        hostTextField.alpha = alpha
        portTextField.alpha = alpha
    }

    private func updateValidationState() {
        if useProxySwitch.isOn {
            let host = (hostTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let portText = (portTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            var portValid = false
            if let port = Int(portText), port >= 1 && port <= 65535 {
                portValid = true
            }
            let isHostValid = !host.isEmpty
            let valid = isHostValid && portValid
            if valid {
                validationLabel.text = ""
            } else {
                validationLabel.text = "Please provide a valid host and port (1-65535)."
            }
        } else {
            validationLabel.text = ""
        }
    }

    private func persistSettings() {
        let s = RuntimeProxySettings.shared
        if useProxySwitch.isOn {
            let host = hostTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
            if let host = host, !host.isEmpty {
                if let port = Int(portTextField.text ?? ""), port >= 1, port <= 65535 {
                    s.useProxy = true
                    s.proxyHost = host
                    s.proxyPort = port
                    return
                }
            }
            // If invalid, do not persist changes
        } else {
            s.useProxy = false
            s.proxyHost = nil
            s.proxyPort = nil
        }
    }

    private func createDoneToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        toolbar.items = [flex, done]
        return toolbar
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == portTextField {
            if string.isEmpty { return true }
            let allowed = CharacterSet.decimalDigits
            if string.rangeOfCharacter(from: allowed.inverted) != nil {
                return false
            }
            let current = textField.text ?? ""
            let newString = (current as NSString).replacingCharacters(in: range, with: string)
            if newString.isEmpty { return true }
            if let value = Int(newString) {
                return value >= 1 && value <= 65535
            }
            return false
        }
        return true
    }
}