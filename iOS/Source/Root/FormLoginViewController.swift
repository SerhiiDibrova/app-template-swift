import UIKit

protocol UsersRepo {
    func getRole(userId: String, password: String) -> String?
}

class UsersRepoImpl: UsersRepo {
    func getRole(userId: String, password: String) -> String? {
        if userId.isEmpty || password.isEmpty { return nil }
        switch (userId.lowercased(), password) {
        case ("admin", "admin"):
            return "Admin"
        case ("cashier", "cashier"):
            return "Cashier"
        case ("salesman", "salesman"):
            return "Salesman"
        default:
            if userId == "guest" {
                return "Guest"
            }
            return "UnknownRole"
        }
    }
}

class AppRouter {
    static func setRoot(_ vc: UIViewController, animated: Bool) {
        guard let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })
                ?.windows
                .first(where: { $0.isKeyWindow }) else {
            return
        }
        window.rootViewController = vc
        if animated {
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil, completion: nil)
        }
    }
}

class FormStartViewController: UIViewController {
    let role: String
    weak var loginController: FormLoginViewController?

    init(role: String, loginController: FormLoginViewController? = nil) {
        self.role = role
        self.loginController = loginController
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.role = ""
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.textAlignment = .center
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)

        switch role {
        case "Admin":
            titleLabel.text = NSLocalizedString("AdminDashboard", comment: "Admin dashboard title")
        case "Cashier":
            titleLabel.text = NSLocalizedString("CashierDashboard", comment: "Cashier dashboard title")
        case "Salesman":
            titleLabel.text = NSLocalizedString("SalesmanDashboard", comment: "Salesman dashboard title")
        default:
            titleLabel.text = role
        }

        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

class FormLoginViewController: UIViewController {

    private let normalForgetColor = UIColor(red: 196.0/255.0, green: 189.0/255.0, blue: 237.0/255.0, alpha: 1.0)
    private let hoverForgetColor = UIColor(red: 55.0/255.0, green: 148.0/255.0, blue: 247.0/255.0, alpha: 1.0)

    private let usersRepo: UsersRepo

    @IBOutlet weak var txtUserId: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var lblForgetPassword: UILabel!
    @IBOutlet weak var btnLogin: UIButton!

    init(usersRepo: UsersRepo = UsersRepoImpl()) {
        self.usersRepo = usersRepo
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.usersRepo = UsersRepoImpl()
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        txtPassword.isSecureTextEntry = true

        lblForgetPassword.textColor = normalForgetColor
        lblForgetPassword.isUserInteractionEnabled = true

        if #available(iOS 13.4, *) {
            let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:)))
            lblForgetPassword.addGestureRecognizer(hover)
        } else {
            let tap = UITapGestureRecognizer(target: self, action: #selector(simulateHoverState))
            lblForgetPassword.addGestureRecognizer(tap)
        }

        // Optional: localize Forget Password label text if needed
        lblForgetPassword.text = NSLocalizedString("ForgetPassword", comment: "Forget password label")
    }

    @objc private func handleHover(_ gesture: UIHoverGestureRecognizer) {
        switch gesture.state {
        case .began, .changed:
            lblForgetPassword.textColor = hoverForgetColor
        case .ended, .cancelled:
            lblForgetPassword.textColor = normalForgetColor
        default:
            break
        }
    }

    @objc private func simulateHoverState() {
        lblForgetPassword.textColor = hoverForgetColor
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.lblForgetPassword.textColor = self.normalForgetColor
        }
    }

    @IBAction func loginTapped(_ sender: UIButton) {
        let userId = txtUserId.text ?? ""
        let password = txtPassword.text ?? ""
        let role = usersRepo.getRole(userId: userId, password: password)

        if role == "Admin" {
            let adminVC = FormStartViewController(role: "Admin", loginController: self)
            AppRouter.setRoot(adminVC, animated: true)
        } else if role == "Cashier" || role == "Salesman" {
            // Two-instance flow: first present a transient FormStart, then replace root with a second instance
            let firstVC = FormStartViewController(role: role ?? "", loginController: self)
            self.present(firstVC, animated: true) {
                let secondVC = FormStartViewController(role: role ?? "", loginController: self)
                AppRouter.setRoot(secondVC, animated: true)
            }
        } else if role == nil {
            let title = NSLocalizedString("LoginFiled", comment: "Login failed title")
            let message = NSLocalizedString("UserIDPasswordIncorrect", comment: "Login failed message")
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
            self.present(alert, animated: true, completion: nil)
        } else {
            let template = NSLocalizedString("RoleReturned", comment: "Role returned")
            let message = String(format: template, role ?? "")
            let alert = UIAlertController(title: NSLocalizedString("RoleReturned", comment: "Role returned"), message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
    }
}