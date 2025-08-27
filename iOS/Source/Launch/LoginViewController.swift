package
import UIKit

protocol MainCoordinating {
    func replaceRootWithMainContainer()
}

protocol AuthManaging {
    func login(username: String, password: String, completion: @escaping (Bool, Error?) -> Void)
    var isLoggedIn: Bool { get }
    func saveToken(_ token: String)
}

final class AuthManager: AuthManaging {
    static let shared = AuthManager()
    private let tokenKey = "auth_token"
    private init() {}

    var isLoggedIn: Bool {
        return token() != nil
    }

    func login(username: String, password: String, completion: @escaping (Bool, Error?) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.8) {
            if username == "user" && password == "pass" {
                self.saveToken("token_\(username)_abc123")
                completion(true, nil)
            } else {
                let error = NSError(domain: "Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid username or password"])
                completion(false, error)
            }
        }
    }

    func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: tokenKey)
        UserDefaults.standard.synchronize()
    }

    private func token() -> String? {
        UserDefaults.standard.string(forKey: tokenKey)
    }
}

final class MainContainerViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let label = UILabel()
        label.text = "Main Container"
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isAccessibilityElement = true
        label.accessibilityLabel = "Main content area"
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

final class MainCoordinator: MainCoordinating {
    static let shared = MainCoordinator()
    private init() {}

    func replaceRootWithMainContainer() {
        guard let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let window = windowScene.windows.first(where: { $0.isKeyWindow }) else {
            return
        }
        let mainContainer = MainContainerViewController()
        window.rootViewController = mainContainer
        window.makeKeyAndVisible()
        UIAccessibility.post(notification: .screenChanged, argument: mainContainer)
    }
}

final class LoginViewController: UIViewController {

    private let authManager: AuthManaging
    private let coordinator: MainCoordinating

    // UI Elements
    private lazy var headerLabel: UILabel = {
        let label = UILabel()
        label.text = "Welcome"
        label.font = UIFont.systemFont(ofSize: 28, weight: .semibold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isAccessibilityElement = true
        label.accessibilityLabel = "Welcome banner"
        return label
    }()

    private lazy var usernameField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Username"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.returnKeyType = .next
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.accessibilityLabel = "Username"
        tf.delegate = self
        return tf
    }()

    private lazy var passwordField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Password"
        tf.borderStyle = .roundedRect
        tf.isSecureTextEntry = true
        tf.returnKeyType = .done
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.accessibilityLabel = "Password"
        tf.delegate = self
        return tf
    }()

    private lazy var loginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Log In", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
        btn.accessibilityLabel = "Log In Button"
        return btn
    }()

    private lazy var errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.numberOfLines = 0
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        label.accessibilityLabel = "Login error message"
        return label
    }()

    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator: UIActivityIndicatorView
        if #available(iOS 13.0, *) {
            indicator = UIActivityIndicatorView(style: .medium)
        } else {
            indicator = UIActivityIndicatorView(style: .gray)
        }
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private lazy var formStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            usernameField,
            passwordField,
            loginButton,
            errorLabel,
            activityIndicator
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        stack.distribution = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // Lifecycle
    init(authManager: AuthManaging, coordinator: MainCoordinating) {
        self.authManager = authManager
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setupAccessibility()
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
    }

    // UI Setup
    private func setupUI() {
        view.addSubview(headerLabel)
        view.addSubview(formStack)

        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            headerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            headerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            formStack.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 32),
            formStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            formStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func setupAccessibility() {
        view.isAccessibilityElement = false
        headerLabel.accessibilityTraits = .header
        usernameField.isAccessibilityElement = true
        passwordField.isAccessibilityElement = true
        loginButton.isAccessibilityElement = true
    }

    // Actions
    @objc private func loginButtonTapped() {
        errorLabel.isHidden = true
        dismissKeyboard()
        attemptLogin()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    // Login flow
    private func attemptLogin() {
        guard let username = usernameField.text, !username.isEmpty else {
            showError("Please enter a username.")
            return
        }
        guard let password = passwordField.text, !password.isEmpty else {
            showError("Please enter a password.")
            return
        }

        showLoading(true)
        authManager.login(username: username, password: password) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.showLoading(false)
                if success {
                    self?.handleLoginSuccess()
                } else {
                    self?.showError(error?.localizedDescription ?? "Login failed. Please try again.")
                }
            }
        }
    }

    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
        UIAccessibility.post(notification: .announcement, argument: message)
    }

    private func showLoading(_ loading: Bool) {
        if loading {
            activityIndicator.startAnimating()
            loginButton.isEnabled = false
            usernameField.isEnabled = false
            passwordField.isEnabled = false
            UIAccessibility.post(notification: .announcement, argument: "Logging in")
        } else {
            activityIndicator.stopAnimating()
            loginButton.isEnabled = true
            usernameField.isEnabled = true
            passwordField.isEnabled = true
            UIAccessibility.post(notification: .announcement, argument: "Login finished")
        }
    }

    private func handleLoginSuccess() {
        coordinator.replaceRootWithMainContainer()
    }
}

// Necessary to make UITextFieldDelegate conformance explicit
extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameField {
            passwordField.becomeFirstResponder()
        } else if textField == passwordField {
            textField.resignFirstResponder()
            loginButtonTapped()
        }
        return true
    }
}