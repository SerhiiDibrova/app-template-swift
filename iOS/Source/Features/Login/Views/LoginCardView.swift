import UIKit

class LoginCardView: UIView, UITextFieldDelegate {

    // MARK: - Public Bindings
    public var onUsernameChanged: ((String) -> Void)?
    public var onPasswordChanged: ((String) -> Void)?
    public var onRememberMeChanged: ((Bool) -> Void)?
    public var onLogin: (() -> Void)?
    public var onForgotPassword: (() -> Void)?

    // MARK: - Public Bindings State
    public var username: String {
        get { return _username }
        set {
            _username = newValue
            usernameField.text = newValue
        }
    }
    public var password: String {
        get { return _password }
        set {
            _password = newValue
            passwordField.text = newValue
        }
    }
    public var rememberMe: Bool {
        get { return rememberMeSwitch.isOn }
        set { rememberMeSwitch.isOn = newValue }
    }

    // MARK: - UI Elements
    private let gradientView = UIView()
    private let gradientLayer = CAGradientLayer()

    private let cardView = UIView()

    private let brandingStack = UIStackView()
    private let logoImageView = UIImageView()
    private let appNameLabel = UILabel()

    private let usernameField = UITextField()
    private let passwordField = UITextField()
    private let usernameIconContainer = UIView()
    private let passwordIconContainer = UIView()

    private let rememberMeSwitch = UISwitch()
    private let rememberMeLabel = UILabel()

    private let loginButton = UIButton(type: .system)
    private let forgotPasswordButton = UIButton(type: .system)

    private let statusLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    // Internal state
    private var _username: String = ""
    private var _password: String = ""

    // Loading state
    private var isLoading: Bool = false

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        setupViews()
        setupConstraints()
        configureInitialState()
    }

    // MARK: - Setup
    private func setupViews() {
        // Gradient background
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(gradientView)

        gradientLayer.colors = [
            UIColor.systemBlue.cgColor,
            UIColor.systemPurple.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        gradientView.layer.addSublayer(gradientLayer)

        // Card
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 12
        cardView.layer.masksToBounds = true
        addSubview(cardView)

        // Branding
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.contentMode = .scaleAspectFit
        if let logo = UIImage(named: "AppLogo") {
            logoImageView.image = logo
        } else {
            logoImageView.image = UIImage(systemName: "bolt.fill")
            logoImageView.tintColor = .systemBlue
        }

        appNameLabel.translatesAutoresizingMaskIntoConstraints = false
        appNameLabel.font = UIFont.boldSystemFont(ofSize: 18)
        appNameLabel.textAlignment = .center
        appNameLabel.textColor = .systemGray
        appNameLabel.text = localized("AppName")

        brandingStack.axis = .vertical
        brandingStack.alignment = .center
        brandingStack.spacing = 8
        brandingStack.translatesAutoresizingMaskIntoConstraints = false
        brandingStack.addArrangedSubview(logoImageView)
        brandingStack.addArrangedSubview(appNameLabel)

        // Username field
        usernameField.translatesAutoresizingMaskIntoConstraints = false
        usernameField.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        usernameField.layer.cornerRadius = 8
        usernameField.clipsToBounds = true
        usernameField.placeholder = localized("UsernamePlaceholder")
        usernameField.delegate = self
        usernameField.leftViewMode = .always
        usernameIconContainer.translatesAutoresizingMaskIntoConstraints = false
        setupLeftIcon(for: usernameField, systemName: "person.fill", in: usernameIconContainer)

        usernameField.accessibilityIdentifier = "LoginUsernameField"
        usernameField.accessibilityHint = localized("UsernameFieldHint")

        // Password field
        passwordField.translatesAutoresizingMaskIntoConstraints = false
        passwordField.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        passwordField.layer.cornerRadius = 8
        passwordField.clipsToBounds = true
        passwordField.isSecureTextEntry = true
        passwordField.placeholder = localized("PasswordPlaceholder")
        passwordField.delegate = self
        passwordField.leftViewMode = .always
        passwordIconContainer.translatesAutoresizingMaskIntoConstraints = false
        setupLeftIcon(for: passwordField, systemName: "lock.fill", in: passwordIconContainer)

        passwordField.accessibilityIdentifier = "LoginPasswordField"
        passwordField.accessibilityHint = localized("PasswordFieldHint")

        // Remember Me
        rememberMeLabel.translatesAutoresizingMaskIntoConstraints = false
        rememberMeLabel.font = UIFont.systemFont(ofSize: 14)
        rememberMeLabel.textColor = .darkGray
        rememberMeLabel.text = localized("RememberMe")

        rememberMeSwitch.translatesAutoresizingMaskIntoConstraints = false
        rememberMeSwitch.addTarget(self, action: #selector(rememberMeChanged), for: .valueChanged)
        rememberMeSwitch.accessibilityIdentifier = "LoginRememberMeSwitch"

        let rememberStack = UIStackView(arrangedSubviews: [rememberMeLabel, rememberMeSwitch])
        rememberStack.axis = .horizontal
        rememberStack.alignment = .center
        rememberStack.spacing = 8
        rememberStack.translatesAutoresizingMaskIntoConstraints = false

        // Login Button
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        loginButton.setTitle(localized("LoginButton"), for: .normal)
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.backgroundColor = UIColor.systemBlue
        loginButton.layer.cornerRadius = 8
        loginButton.layer.masksToBounds = true
        loginButton.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)
        loginButton.accessibilityIdentifier = "LoginButton"

        // Forgot Password
        forgotPasswordButton.translatesAutoresizingMaskIntoConstraints = false
        let forgotTitle = NSAttributedString(
            string: localized("ForgotPassword"),
            attributes: [
                .foregroundColor: UIColor.systemBlue,
                .underlineStyle: NSUnderlineStyle.single.rawValue
            ]
        )
        forgotPasswordButton.setAttributedTitle(forgotTitle, for: .normal)
        forgotPasswordButton.addTarget(self, action: #selector(didTapForgotPassword), for: .touchUpInside)
        forgotPasswordButton.contentHorizontalAlignment = .center
        forgotPasswordButton.accessibilityIdentifier = "ForgotPasswordButton"

        // Status
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textColor = .systemRed
        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center
        statusLabel.isHidden = true
        statusLabel.accessibilityIdentifier = "LoginStatusLabel"
        statusLabel.isAccessibilityElement = true

        // Activity Indicator
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true

        // Assemble form
        let formStack = UIStackView(arrangedSubviews: [
            usernameField,
            passwordField,
            rememberStack,
            loginButton,
            forgotPasswordButton,
            statusLabel
        ])
        formStack.axis = .vertical
        formStack.spacing = 12
        formStack.translatesAutoresizingMaskIntoConstraints = false

        // Build hierarchy
        cardView.addSubview(brandingStack)
        cardView.addSubview(formStack)
        cardView.addSubview(activityIndicator)
        addSubview(gradientView) // ensure gradient is at back in view hierarchy

        // Subview arrangement for clear accessibility order
        addSubview(cardView)
    }

    private func setupLeftIcon(for textField: UITextField, systemName: String, in container: UIView) {
        container.translatesAutoresizingMaskIntoConstraints = false
        // fixed intrinsic size for reliable Auto Layout
        container.widthAnchor.constraint(equalToConstant: 40).isActive = true
        container.heightAnchor.constraint(equalToConstant: 28).isActive = true

        let imageView = UIImageView(image: UIImage(systemName: systemName))
        imageView.tintColor = .gray
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(imageView)

        NSLayoutConstraint.activate([
            imageView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            imageView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 6),
            imageView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -6),
            imageView.heightAnchor.constraint(equalToConstant: 20),
            imageView.widthAnchor.constraint(equalToConstant: 20)
        ])

        textField.leftView = container
        textField.rightViewMode = .never
        textField.borderStyle = .none
    }

    private func configureInitialState() {
        // Bindings
        usernameField.addTarget(self, action: #selector(usernameChanged), for: .editingChanged)
        passwordField.addTarget(self, action: #selector(passwordChanged), for: .editingChanged)
        rememberMeSwitch.addTarget(self, action: #selector(rememberMeChanged), for: .valueChanged)

        // Initial values
        username = _username
        password = _password
        rememberMe = rememberMeSwitch.isOn

        // Return key handling
        usernameField.returnKeyType = .next
        passwordField.returnKeyType = .done
        usernameField.enablesReturnKeyAutomatically = true

        // Accessibility
        isAccessibilityElement = false
        accessibilityElements = [
            usernameField,
            passwordField,
            rememberMeSwitch,
            loginButton,
            forgotPasswordButton,
            statusLabel
        ]
    }

    // MARK: - Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = gradientView.bounds
    }

    // MARK: - Bindings
    public var usernameValue: String {
        get { return _username }
        set { _username = newValue; usernameField.text = newValue }
    }

    // Direct public accessors (matching the design)
    public var _usernameKey: String { return _username }
    public var _passwordKey: String { return _password }

    // MARK: - Actions
    @objc private func didTapLogin() {
        endEditing(true)
        onLogin?()
    }

    @objc private func didTapForgotPassword() {
        onForgotPassword?()
    }

    @objc private func usernameChanged() {
        _username = usernameField.text ?? ""
        onUsernameChanged?(_username)
    }

    @objc private func passwordChanged() {
        _password = passwordField.text ?? ""
        onPasswordChanged?(_password)
    }

    @objc private func rememberMeChanged() {
        onRememberMeChanged?(rememberMeSwitch.isOn)
    }

    // Keyboard navigation
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === usernameField {
            passwordField.becomeFirstResponder()
            return false
        } else if textField === passwordField {
            didTapLogin()
            return true
        }
        return true
    }

    // MARK: - Loading State
    public func setLoading(_ loading: Bool) {
        isLoading = loading
        if loading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        // Disable all interactive controls during loading
        usernameField.isEnabled = !loading
        passwordField.isEnabled = !loading
        rememberMeSwitch.isEnabled = !loading
        loginButton.isEnabled = !loading
        forgotPasswordButton.isEnabled = !loading
        // If loading, ensure keyboard is dismissed
        if loading {
            endEditing(true)
        }
    }

    // MARK: - Helpers
    private func localized(_ key: String) -> String {
        return NSLocalizedString(key, tableName: "FormLogin", bundle: .main, value: key, comment: "")
    }

    // MARK: - Public Methods
    public func setStatusMessage(_ message: String?, color: UIColor = .systemRed) {
        if let msg = message, !msg.isEmpty {
            statusLabel.text = msg
            statusLabel.textColor = color
            statusLabel.isHidden = false
        } else {
            statusLabel.text = nil
            statusLabel.isHidden = true
        }
    }

    // MARK: - Layout Helpers
    private func setupConstraints() {
        // Gradient fills background
        NSLayoutConstraint.activate([
            gradientView.topAnchor.constraint(equalTo: topAnchor),
            gradientView.bottomAnchor.constraint(equalTo: bottomAnchor),
            gradientView.leadingAnchor.constraint(equalTo: leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        // Card constraints
        NSLayoutConstraint.activate([
            cardView.centerXAnchor.constraint(equalTo: centerXAnchor),
            cardView.centerYAnchor.constraint(equalTo: centerYAnchor),
            cardView.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, multiplier: 0.9)
        ])

        // Branding layout
        NSLayoutConstraint.activate([
            brandingStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 24),
            brandingStack.centerXAnchor.constraint(equalTo: cardView.centerXAnchor)
        ])

        // Username and Password heights
        NSLayoutConstraint.activate([
            usernameField.heightAnchor.constraint(equalToConstant: 44),
            passwordField.heightAnchor.constraint(equalToConstant: 44)
        ])

        // Form layout
        if let formStack = cardView.subviews.compactMap({ $0 as? UIStackView }).first {
            NSLayoutConstraint.activate([
                formStack.topAnchor.constraint(equalTo: brandingStack.bottomAnchor, constant: 20),
                formStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
                formStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20)
            ])

            // Status label constraints
            if let statusLabel = formStack.arrangedSubviews.last as? UILabel {
                NSLayoutConstraint.activate([
                    statusLabel.leadingAnchor.constraint(equalTo: formStack.leadingAnchor),
                    statusLabel.trailingAnchor.constraint(equalTo: formStack.trailingAnchor)
                ])
            }

            // ForgotPassword button height
            if formStack.arrangedSubviews.contains(where: { $0 === forgotPasswordButton }) {
                forgotPasswordButton.heightAnchor.constraint(equalToConstant: 20).isActive = true
            }

            // Activity indicator alignment with login button
            if let loginBtn = formStack.arrangedSubviews.first(where: { $0 === loginButton }) as? UIButton {
                NSLayoutConstraint.activate([
                    activityIndicator.centerYAnchor.constraint(equalTo: loginBtn.centerYAnchor),
                    activityIndicator.leadingAnchor.constraint(equalTo: loginBtn.trailingAnchor, constant: 8)
                ])
            }
        }

        // Left icon constraints (sizes)
        NSLayoutConstraint.activate([
            usernameIconContainer.widthAnchor.constraint(equalToConstant: 40),
            usernameIconContainer.heightAnchor.constraint(equalToConstant: 28),
            passwordIconContainer.widthAnchor.constraint(equalToConstant: 40),
            passwordIconContainer.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    // Ensure layout if view bounds change
    override func updateConstraints() {
        super.updateConstraints()
        // No-op but reserved for future constraints updates
    }
}