import UIKit

struct AppSession {
    let userId: String
}

enum LoginStatusType {
    case neutral
    case info
    case warning
    case error
}

enum LoginErrorTarget {
    case username
    case password
    case none
}

struct LoginStatus {
    let type: LoginStatusType
    let message: String
    let target: LoginErrorTarget?
}

protocol LoginCoordinating {
    func presentMainShell(with session: AppSession)
    func showForgotPassword()
    func closeLoginScreen()
}

protocol LoginViewModelProviding {
    var onStatusUpdate: ((LoginStatus) -> Void)? { get set }
    var onLoadingStateChange: ((Bool) -> Void)? { get set }
    var onLoginSucceeded: ((AppSession) -> Void)? { get set }
    var onForgotPasswordRequested: (() -> Void)? { get set }
    func login(username: String, password: String, rememberMe: Bool)
    func forgotPassword()
}

class LoginCardView: UIView {
    let logoImageView = UIImageView()
    let appNameLabel = UILabel()
    let usernameTextField = UITextField()
    let passwordTextField = UITextField()
    let rememberMeSwitch = UISwitch()
    private let rememberMeLabel = UILabel()
    let loginButton = UIButton(type: .system)
    let forgotPasswordButton = UIButton(type: .system)
    let statusLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    var username: String { usernameTextField.text ?? "" }
    var password: String { passwordTextField.text ?? "" }
    var isRememberMeOn: Bool { rememberMeSwitch.isOn }

    var onLoginRequested: (() -> Void)?
    var onForgotPasswordRequested: (() -> Void)?
    var onUsernameReturn: (() -> Void)?
    var onPasswordReturn: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    func setUsername(_ username: String) {
        usernameTextField.text = username
    }

    func setRememberMe(_ on: Bool) {
        rememberMeSwitch.isOn = on
    }

    func setLoading(_ isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        usernameTextField.isEnabled = !isLoading
        passwordTextField.isEnabled = !isLoading
        loginButton.isEnabled = !isLoading
        forgotPasswordButton.isEnabled = !isLoading
        rememberMeSwitch.isEnabled = !isLoading
    }

    func clearPassword() {
        passwordTextField.text = ""
    }

    private func setupView() {
        self.layer.cornerRadius = 14
        self.layer.masksToBounds = true
        self.backgroundColor = UIColor(white: 1.0, alpha: 0.92)
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOpacity = 0.15
        self.layer.shadowOffset = CGSize(width: 0, height: 6)
        self.layer.shadowRadius = 10

        logoImageView.contentMode = .scaleAspectFit
        appNameLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        appNameLabel.textAlignment = .center

        usernameTextField.borderStyle = .roundedRect
        usernameTextField.autocapitalizationType = .none
        usernameTextField.autocorrectionType = .no
        usernameTextField.returnKeyType = .next
        usernameTextField.clearButtonMode = .whileEditing
        usernameTextField.placeholder = NSLocalizedString("FormLogin.Username.Placeholder", tableName: "FormLogin", value: "Username", comment: "Username")

        passwordTextField.borderStyle = .roundedRect
        passwordTextField.isSecureTextEntry = true
        passwordTextField.returnKeyType = .done
        passwordTextField.placeholder = NSLocalizedString("FormLogin.Password.Placeholder", tableName: "FormLogin", value: "Password", comment: "Password")

        rememberMeLabel.text = NSLocalizedString("FormLogin.RememberMe.Label", tableName: "FormLogin", value: "Remember Me", comment: "Remember Me")

        loginButton.setTitle(NSLocalizedString("FormLogin.Button.Login", tableName: "FormLogin", value: "Login", comment: "Login"), for: .normal)
        forgotPasswordButton.setTitle(NSLocalizedString("FormLogin.Button.ForgotPassword", tableName: "FormLogin", value: "Forgot Password?", comment: "Forgot Password?"), for: .normal)

        statusLabel.font = UIFont.systemFont(ofSize: 13)
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center

        activityIndicator.hidesWhenStopped = true

        loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
        forgotPasswordButton.addTarget(self, action: #selector(forgotPasswordTapped), for: .touchUpInside)

        usernameTextField.addTarget(self, action: #selector(handleUsernameReturn), for: .editingDidEndOnExit)
        passwordTextField.addTarget(self, action: #selector(handlePasswordReturn), for: .editingDidEndOnExit)

        usernameTextField.accessibilityLabel = NSLocalizedString("FormLogin.Username.Field.Label", tableName: "FormLogin", value: "Username field", comment: "Username field")
        passwordTextField.accessibilityLabel = NSLocalizedString("FormLogin.Password.Field.Label", tableName: "FormLogin", value: "Password field", comment: "Password field")
        loginButton.accessibilityLabel = NSLocalizedString("FormLogin.Button.Login.Label", tableName: "FormLogin", value: "Login button", comment: "Login button")
        forgotPasswordButton.accessibilityLabel = NSLocalizedString("FormLogin.Button.ForgotPassword.Label", tableName: "FormLogin", value: "Forgot password button", comment: "Forgot password button")

        let verticalStack = UIStackView(arrangedSubviews: [
            logoImageView,
            appNameLabel,
            usernameTextField,
            passwordTextField,
            horizontalRememberStack(),
            loginButton,
            forgotPasswordButton,
            statusLabel,
            activityIndicator
        ])
        verticalStack.axis = .vertical
        verticalStack.spacing = 12
        verticalStack.alignment = .fill
        verticalStack.translatesAutoresizingMaskIntoConstraints = false

        addSubview(verticalStack)

        NSLayoutConstraint.activate([
            verticalStack.topAnchor.constraint(equalTo: self.topAnchor, constant: 20),
            verticalStack.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 20),
            verticalStack.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -20),
            verticalStack.bottomAnchor.constraint(lessThanOrEqualTo: self.bottomAnchor, constant: -20)
        ])

        logoImageView.heightAnchor.constraint(equalToConstant: 60).isActive = true
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.contentMode = .scaleAspectFit

        appNameLabel.text = NSLocalizedString("FormLogin.AppName", tableName: "FormLogin", value: "App Name", comment: "App Name")
    }

    private func horizontalRememberStack() -> UIStackView {
        let stack = UIStackView(arrangedSubviews: [rememberMeLabel, rememberMeSwitch])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        rememberMeLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        return stack
    }

    @objc private func loginButtonTapped() {
        onLoginRequested?()
    }

    @objc private func forgotPasswordTapped() {
        onForgotPasswordRequested?()
    }

    @objc private func handleUsernameReturn() {
        onUsernameReturn?()
    }

    @objc private func handlePasswordReturn() {
        onPasswordReturn?()
    }

    func setAccessibilityForElements() {
        // Placeholder for additional accessibility setup if needed
    }
    func setLocalizationPlaceholders() {
        usernameTextField.placeholder = NSLocalizedString("FormLogin.Username.Placeholder", tableName: "FormLogin", value: "Username", comment: "Username")
        passwordTextField.placeholder = NSLocalizedString("FormLogin.Password.Placeholder", tableName: "FormLogin", value: "Password", comment: "Password")
    }
}

class LoginViewController: UIViewController {

    private let viewModel: LoginViewModelProviding
    private let coordinator: LoginCoordinating
    private let loginCardView = LoginCardView()

    private let gradientLayer = CAGradientLayer()

    private struct RememberKeys {
        static let enabled = "FormLogin_RememberMe_Enabled"
        static let username = "FormLogin_RememberMe_Username"
    }

    init(viewModel: LoginViewModelProviding, coordinator: LoginCoordinating) {
        self.viewModel = viewModel
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationCapturesStatusBarAppearance = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        applyEnterpriseTheme()
        setupLoginCard()
        centerLoginCard()
        bindViewModel()
        loadRememberedUser()
        loginCardView.clearPassword()
        view.accessibilityElements = [loginCardView]
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    private func applyEnterpriseTheme() {
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            UIColor(red: 0.15, green: 0.55, blue: 0.92, alpha: 1.0).cgColor,
            UIColor(red: 0.15, green: 0.80, blue: 0.60, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        if gradientLayer.superlayer == nil {
            view.layer.insertSublayer(gradientLayer, at: 0)
        }
        loginCardView.layer.cornerRadius = 16
        loginCardView.layer.masksToBounds = true
        loginCardView.layer.shadowColor = UIColor.black.cgColor
        loginCardView.layer.shadowOpacity = 0.15
        loginCardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        loginCardView.layer.shadowRadius = 8
    }

    private func setupLoginCard() {
        view.addSubview(loginCardView)
        loginCardView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            loginCardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loginCardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            loginCardView.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.9),
            loginCardView.heightAnchor.constraint(greaterThanOrEqualToConstant: 280)
        ])

        loginCardView.onLoginRequested = { [weak self] in
            self?.handleLogin()
        }
        loginCardView.onForgotPasswordRequested = { [weak self] in
            self?.coordinator.showForgotPassword()
        }
        loginCardView.onUsernameReturn = { [weak self] in
            self?.loginCardView.passwordTextField.becomeFirstResponder()
        }
        loginCardView.onPasswordReturn = { [weak self] in
            self?.handleLogin()
        }

        loginCardView.loginButton.accessibilityHint = NSLocalizedString("FormLogin.Button.Login.Hint", tableName: "FormLogin", value: "Login action", comment: "Login action hint")
        loginCardView.passwordTextField.isAccessibilityElement = true
        loginCardView.usernameTextField.isAccessibilityElement = true
        loginCardView.forgotPasswordButton.isAccessibilityElement = true

        loginCardView.setLocalizationPlaceholders()
    }

    private func centerLoginCard() {
        // Centering is handled by constraints
    }

    private func bindViewModel() {
        viewModel.onStatusUpdate = { [weak self] status in
            DispatchQueue.main.async {
                self?.updateStatus(status)
            }
        }
        viewModel.onLoadingStateChange = { [weak self] isLoading in
            DispatchQueue.main.async {
                self?.loginCardView.setLoading(isLoading)
            }
        }
        viewModel.onLoginSucceeded = { [weak self] session in
            DispatchQueue.main.async {
                self?.coordinator.presentMainShell(with: session)
                self?.coordinator.closeLoginScreen()
            }
        }
        // For completeness; navigation via coordinator is preferred
        viewModel.onForgotPasswordRequested = { [weak self] in
            DispatchQueue.main.async {
                self?.coordinator.showForgotPassword()
            }
        }
    }

    private func loadRememberedUser() {
        let defaults = UserDefaults.standard
        let enabled = defaults.bool(forKey: RememberKeys.enabled)
        if enabled {
            let username = defaults.string(forKey: RememberKeys.username) ?? ""
            loginCardView.setUsername(username)
            loginCardView.setRememberMe(true)
        } else {
            loginCardView.setRememberMe(false)
        }
    }

    private func saveRememberedUser(username: String, remember: Bool) {
        let defaults = UserDefaults.standard
        defaults.set(remember, forKey: RememberKeys.enabled)
        if remember {
            defaults.set(username, forKey: RememberKeys.username)
        } else {
            defaults.removeObject(forKey: RememberKeys.username)
        }
        defaults.synchronize()
    }

    private func handleLogin() {
        let username = loginCardView.username
        let password = loginCardView.password
        let remember = loginCardView.isRememberMeOn

        saveRememberedUser(username: username, remember: remember)
        loginCardView.clearPassword()
        viewModel.login(username: username, password: password, rememberMe: remember)
    }

    private func updateStatus(_ status: LoginStatus) {
        switch status.type {
        case .neutral:
            loginCardView.statusLabel.textColor = UIColor.darkText
        case .info:
            loginCardView.statusLabel.textColor = UIColor.systemBlue
        case .warning:
            loginCardView.statusLabel.textColor = UIColor.systemOrange
        case .error:
            loginCardView.statusLabel.textColor = UIColor.systemRed
        }

        var message = status.message
        if status.type == .error && message.isEmpty {
            message = NSLocalizedString("FormLogin.Error.Generic", tableName: "FormLogin", value: "An unexpected error occurred. Please try again.", comment: "Generic error")
            Logger.log("Generic login error shown to user.", level: "Error")
        }

        // Refocus inputs based on error target if provided
        if let target = status.target {
            switch target {
            case .username:
                loginCardView.usernameTextField.becomeFirstResponder()
            case .password:
                loginCardView.passwordTextField.becomeFirstResponder()
            case .none:
                break
            }
        }

        loginCardView.statusLabel.text = message
        loginCardView.statusLabel.isHidden = message.isEmpty
    }
}

// Simple logger for unexpected errors
struct Logger {
    static func log(_ message: String, level: String = "Error") {
        print("[\(level)] \(message)")
    }
}