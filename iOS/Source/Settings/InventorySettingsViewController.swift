package InventorySettings
import UIKit

extension Notification.Name {
    static let inventorySettingsChanged = Notification.Name("inventorySettingsChanged")
}

class InventorySettings {
    static let shared = InventorySettings()

    var refreshInterval: Int {
        didSet {
            if oldValue != refreshInterval {
                NotificationCenter.default.post(name: .inventorySettingsChanged, object: nil)
            }
        }
    }

    var bindOnStart: Bool {
        didSet {
            if oldValue != bindOnStart {
                NotificationCenter.default.post(name: .inventorySettingsChanged, object: nil)
            }
        }
    }

    enum ConnectionState {
        case disconnected
        case connecting
        case connected
    }

    var connectionState: ConnectionState {
        didSet {
            NotificationCenter.default.post(name: .inventorySettingsChanged, object: nil)
        }
    }

    private init() {
        refreshInterval = 60
        bindOnStart = true
        connectionState = .disconnected
    }

    func resetToDefaults() {
        refreshInterval = 60
        bindOnStart = true
        connectionState = .disconnected
    }

    func simulateConnectionValidation(completion: @escaping () -> Void) {
        connectionState = .connecting
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.connectionState = .connected
            NotificationCenter.default.post(name: .inventorySettingsChanged, object: nil)
            completion()
        }
    }

    func bindToInventoryDBIfNeeded(completion: @escaping () -> Void) {
        if bindOnStart {
            simulateConnectionValidation(completion: completion)
        } else {
            connectionState = .disconnected
            completion()
        }
    }
}

class InventorySettingsViewController: UIViewController, UITextFieldDelegate {

    private let intervalLabel = UILabel()
    private let intervalTextField = UITextField()
    private let stepperInterval = UIStepper()

    private let bindLabel = UILabel()
    private let bindSwitch = UISwitch()

    private let statusLabel = UILabel()
    private let statusBadgeView = UIView()
    private let statusBadgeLabel = UILabel()

    private let resetButton = UIButton(type: .system)

    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        setupUI()
        loadInitialValues()
        NotificationCenter.default.addObserver(self, selector: #selector(handleSettingsChanged), name: .inventorySettingsChanged, object: nil)

        if InventorySettings.shared.bindOnStart {
            InventorySettings.shared.bindToInventoryDBIfNeeded { }
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        let titleLabel = UILabel()
        titleLabel.text = "Inventory Settings"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        intervalLabel.text = "Data Refresh Interval (1–1440) minutes"
        intervalLabel.font = UIFont.systemFont(ofSize: 16)

        intervalTextField.borderStyle = .roundedRect
        intervalTextField.keyboardType = .numberPad
        intervalTextField.textAlignment = .right
        intervalTextField.delegate = self
        intervalTextField.translatesAutoresizingMaskIntoConstraints = false
        intervalTextField.widthAnchor.constraint(equalToConstant: 90).isActive = true

        stepperInterval.minimumValue = 1
        stepperInterval.maximumValue = 1440
        stepperInterval.stepValue = 1
        stepperInterval.addTarget(self, action: #selector(stepperChanged), for: .valueChanged)
        stepperInterval.translatesAutoresizingMaskIntoConstraints = false

        let intervalStack = UIStackView(arrangedSubviews: [intervalTextField, stepperInterval])
        intervalStack.axis = .horizontal
        intervalStack.alignment = .center
        intervalStack.spacing = 12
        intervalStack.translatesAutoresizingMaskIntoConstraints = false

        let intervalContainer = UIStackView(arrangedSubviews: [intervalLabel, intervalStack])
        intervalContainer.axis = .vertical
        intervalContainer.alignment = .fill
        intervalContainer.spacing = 8
        intervalContainer.translatesAutoresizingMaskIntoConstraints = false

        bindLabel.text = "Bind to inventory DB on start"
        bindLabel.font = UIFont.systemFont(ofSize: 16)

        let bindRowStack = UIStackView(arrangedSubviews: [bindLabel, bindSwitch])
        bindRowStack.axis = .horizontal
        bindRowStack.alignment = .center
        bindRowStack.spacing = 12
        bindRowStack.distribution = .fill
        bindRowStack.translatesAutoresizingMaskIntoConstraints = false

        bindSwitch.addTarget(self, action: #selector(bindSwitchChanged), for: .valueChanged)

        statusLabel.text = "Connection status:"
        statusLabel.font = UIFont.systemFont(ofSize: 16)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        statusBadgeView.backgroundColor = .red
        statusBadgeView.layer.cornerRadius = 14
        statusBadgeView.clipsToBounds = true
        statusBadgeView.translatesAutoresizingMaskIntoConstraints = false
        statusBadgeView.widthAnchor.constraint(equalToConstant: 28).isActive = true
        statusBadgeView.heightAnchor.constraint(equalToConstant: 28).isActive = true

        statusBadgeLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        statusBadgeLabel.textColor = .white
        statusBadgeLabel.textAlignment = .center
        statusBadgeLabel.translatesAutoresizingMaskIntoConstraints = false

        statusBadgeView.addSubview(statusBadgeLabel)
        NSLayoutConstraint.activate([
            statusBadgeLabel.centerXAnchor.constraint(equalTo: statusBadgeView.centerXAnchor),
            statusBadgeLabel.centerYAnchor.constraint(equalTo: statusBadgeView.centerYAnchor),
        ])

        let statusContainer = UIStackView(arrangedSubviews: [statusLabel, statusBadgeView])
        statusContainer.axis = .horizontal
        statusContainer.alignment = .center
        statusContainer.spacing = 12
        statusContainer.translatesAutoresizingMaskIntoConstraints = false

        resetButton.setTitle("Reset to Defaults", for: .normal)
        resetButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        resetButton.backgroundColor = .systemBlue
        resetButton.setTitleColor(.white, for: .normal)
        resetButton.layer.cornerRadius = 8
        resetButton.translatesAutoresizingMaskIntoConstraints = false
        resetButton.addTarget(self, action: #selector(resetToDefaults), for: .touchUpInside)
        resetButton.clipsToBounds = true

        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(intervalContainer)
        contentStack.addArrangedSubview(bindRowStack)
        contentStack.addArrangedSubview(statusContainer)
        contentStack.addArrangedSubview(resetButton)

        view.addSubview(contentStack)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            titleLabel.heightAnchor.constraint(equalToConstant: 28),
            contentStack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            resetButton.heightAnchor.constraint(equalToConstant: 44),
            resetButton.widthAnchor.constraint(equalTo: contentStack.widthAnchor)
        ])
    }

    private func loadInitialValues() {
        let s = InventorySettings.shared
        intervalTextField.text = "\(max(1, min(1440, s.refreshInterval)))"
        stepperInterval.value = Double(max(1, min(1440, s.refreshInterval)))
        bindSwitch.isOn = s.bindOnStart
        updateConnectionBadge(state: s.connectionState)
        validateIntervalIfNeeded()
    }

    @objc private func handleSettingsChanged() {
        loadInitialValues()
    }

    @objc private func stepperChanged() {
        let newVal = Int(stepperInterval.value)
        intervalTextField.text = "\(newVal)"
        InventorySettings.shared.refreshInterval = newVal
        validateIntervalIfNeeded()
    }

    @objc private func bindSwitchChanged() {
        InventorySettings.shared.bindOnStart = bindSwitch.isOn
        InventorySettings.shared.bindToInventoryDBIfNeeded { }
    }

    @objc private func resetToDefaults() {
        InventorySettings.shared.resetToDefaults()
        loadInitialValues()
    }

    private func updateConnectionBadge(state: InventorySettings.ConnectionState) {
        switch state {
        case .connected:
            statusBadgeView.backgroundColor = .systemGreen
            statusBadgeLabel.text = "Connected"
        case .connecting:
            statusBadgeView.backgroundColor = .systemYellow
            statusBadgeLabel.text = "Connecting"
        case .disconnected:
            statusBadgeView.backgroundColor = .systemRed
            statusBadgeLabel.text = "Disconnected"
        }
    }

    private func validateIntervalIfNeeded() {
        let v = InventorySettings.shared.refreshInterval
        var clamped = v
        var changed = false
        if v < 1 {
            clamped = 1
            changed = true
        } else if v > 1440 {
            clamped = 1440
            changed = true
        }
        if changed {
            InventorySettings.shared.refreshInterval = clamped
            intervalTextField.text = "\(clamped)"
            stepperInterval.value = Double(clamped)
        }
        updateConnectionBadge(state: InventorySettings.shared.connectionState)
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        guard textField == intervalTextField else { return }
        if let text = textField.text, let value = Int(text) {
            var clamped = value
            if clamped < 1 { clamped = 1 }
            if clamped > 1440 { clamped = 1440 }
            if clamped != InventorySettings.shared.refreshInterval {
                InventorySettings.shared.refreshInterval = clamped
            }
            intervalTextField.text = "\(clamped)"
            stepperInterval.value = Double(clamped)
        } else {
            intervalTextField.text = "\(InventorySettings.shared.refreshInterval)"
        }
        validateIntervalIfNeeded()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true)
    }
}