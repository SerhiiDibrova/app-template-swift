package FormLogin
import UIKit

class FormLoginViewController: UIViewController, UITextFieldDelegate, UIPointerInteractionDelegate {

    internal let userIdTextField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.returnKeyType = .next
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.accessibilityLabel = NSLocalizedString("UserId_Accessibility_Label", comment: "User ID field accessibility label")
        tf.placeholder = NSLocalizedString("UserId_Placeholder", comment: "User ID placeholder")
        return tf
    }()

    internal let passwordTextField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.isSecureTextEntry = true
        tf.returnKeyType = .done
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.accessibilityLabel = NSLocalizedString("Password_Accessibility_Label", comment: "Password field accessibility label")
        tf.placeholder = NSLocalizedString("Password_Placeholder", comment: "Password placeholder")
        return tf
    }()

    internal let loginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setTitle(NSLocalizedString("Login_Button_Title", comment: "Login button title"), for: .normal)
        btn.accessibilityLabel = NSLocalizedString("Login_Button_Accessibility_Label", comment: "Login button accessibility label")
        return btn
    }()

    internal lazy var forgetPasswordLabel: UILabel = {
        let lbl = UILabel()
        lbl.translatesAutoresizingMaskIntoConstraints = false
        lbl.text = NSLocalizedString("ForgetPassword_Text", comment: "Forget password text")
        lbl.isUserInteractionEnabled = true
        lbl.textColor = FormLoginViewController.ForgetPasswordLeaveColor
        return lbl
    }()

    private static let ForgetPasswordLeaveColor: UIColor = .systemBlue
    private static let ForgetPasswordHoverColor: UIColor = .systemIndigo

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleNil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setupActions()
        setupAccessibilityOrder()
        configureForgetPasswordHover()
    }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [
            userIdTextField,
            passwordTextField,
            loginButton,
            forgetPasswordLabel
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])

        userIdTextField.delegate = self
        passwordTextField.delegate = self
    }

    private func setupActions() {
        loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)

        let forgetTap = UITapGestureRecognizer(target: self, action: #selector(forgetPasswordTapped))
        forgetPasswordLabel.addGestureRecognizer(forgetTap)
    }

    private func setupAccessibilityOrder() {
        self.view.accessibilityElements = [userIdTextField, passwordTextField, loginButton, forgetPasswordLabel]
    }

    private func configureForgetPasswordHover() {
        if #available(iOS 13.0, *) {
            let pointer = UIPointerInteraction(delegate: self)
            forgetPasswordLabel.addInteraction(pointer)
        }

        if #available(iOS 13.4, *) {
            let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleForgotPasswordHover(_:)))
            forgetPasswordLabel.addGestureRecognizer(hover)
        }
    }

    @objc private func forgetPasswordTapped() {
        let alert = UIAlertController(title: NSLocalizedString("ForgetPassword_Title", comment: "Forget password title"),
                                      message: NSLocalizedString("ForgetPassword_Message", comment: "Forget password message"),
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    @objc private func handleForgotPasswordHover(_ recognizer: UIHoverGestureRecognizer) {
        switch recognizer.state {
        case .began, .changed:
            forgetPasswordLabel.textColor = FormLoginViewController.ForgetPasswordHoverColor
        case .ended, .cancelled:
            forgetPasswordLabel.textColor = FormLoginViewController.ForgetPasswordLeaveColor
        default:
            break
        }
    }

    @objc private func loginButtonTapped() {
        let userId = userIdTextField.text ?? ""
        let password = passwordTextField.text ?? ""

        guard let identityRepository = AppHost.shared.identityRepository else {
            let alert = UIAlertController(
                title: NSLocalizedString("AuthLayer_NotConfigured_Title", comment: "Authentication layer not configured title"),
                message: NSLocalizedString("AuthLayer_NotConfigured_Message", comment: "Authentication layer not configured message"),
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }

        let roleValue = identityRepository.resolveUserRole(userId: userId, password: password)
        if let roleValue = roleValue {
            let roleDescription: String
            if let r = roleValue as? String {
                roleDescription = r.lowercased()
            } else {
                roleDescription = String(describing: roleValue).lowercased()
            }

            if roleDescription == "admin" {
                let adminVC = AdminMainViewController()
                replaceRoot(with: adminVC)
            } else if roleDescription == "cashier" || roleDescription == "salesman" {
                let main1 = MainViewController()
                let main2 = MainViewController()
                let container = UIViewController()
                container.modalPresentationStyle = .fullScreen

                let stack = UIStackView(arrangedSubviews: [main1.view, main2.view])
                stack.axis = .horizontal
                stack.distribution = .fillEqually
                stack.translatesAutoresizingMaskIntoConstraints = false

                container.addChild(main1)
                container.addChild(main2)
                main1.didMove(toParent: container)
                main2.didMove(toParent: container)

                container.view.addSubview(stack)
                NSLayoutConstraint.activate([
                    stack.topAnchor.constraint(equalTo: container.view.topAnchor),
                    stack.bottomAnchor.constraint(equalTo: container.view.bottomAnchor),
                    stack.leadingAnchor.constraint(equalTo: container.view.leadingAnchor),
                    stack.trailingAnchor.constraint(equalTo: container.view.trailingAnchor)
                ])

                present(container, animated: true, completion: nil)
            } else {
                let alert = UIAlertController(
                    title: NSLocalizedString("Login_Diagnostic_Title", comment: "Login diagnostic title"),
                    message: String(format: NSLocalizedString("Login_Diagnostic_Message_Role", comment: "Unknown role diagnostic message"), roleDescription),
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
                present(alert, animated: true, completion: nil)
            }
        } else {
            let alert = UIAlertController(
                title: NSLocalizedString("Login_Error_Title", comment: "Login error title"),
                message: NSLocalizedString("Login_Error_Message_NoRole", comment: "Login error no role message"),
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
        }
    }

    private func replaceRoot(with vc: UIViewController) {
        if let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
           let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
            window.rootViewController = vc
            window.makeKeyAndVisible()
        } else if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
            window.rootViewController = vc
            window.makeKeyAndVisible()
        } else {
            present(vc, animated: true, completion: nil)
        }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == userIdTextField {
            passwordTextField.becomeFirstResponder()
        } else if textField == passwordTextField {
            view.endEditing(true)
            loginButtonTapped()
        }
        return true
    }

    // UIPointerInteractionDelegate
    func pointerInteraction(_ interaction: UIPointerInteraction, regionFor region: UIPointerRegionRequest, defaultRegion: UIPointerRegion) -> UIPointerRegion? {
        return defaultRegion
    }

    func pointerInteraction(_ interaction: UIPointerInteraction, styleFor region: UIPointerRegion) -> UIPointerStyle? {
        return nil
    }
}

// Placeholder view controller classes representing destinations.
// In the real project these would be provided by the app's architecture.
class AdminMainViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGreen
    }
}

class MainViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemTeal
    }
}