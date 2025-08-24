import UIKit

public protocol IdentityRepository: AnyObject {
    func currentUserName() -> String?
    func isAdmin() -> Bool
}

public final class AdminMainViewController: UIViewController {
    private let identityRepository: IdentityRepository?

    public init(identityRepository: IdentityRepository? = nil) {
        self.identityRepository = identityRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override public func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = {
            if #available(iOS 13.0, *) {
                return UIColor.systemBackground
            } else {
                return UIColor.white
            }
        }()
        configureUI()
    }

    private func configureUI() {
        let titleLabel = UILabel()
        titleLabel.text = "Admin Dashboard"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        let currentUser = identityRepository?.currentUserName()
        let subtitleLabel = UILabel()
        if let name = currentUser {
            subtitleLabel.text = "Welcome, \(name)"
        } else {
            subtitleLabel.text = "Welcome, Administrator"
        }
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subtitleLabel)

        let panelColor: UIColor = {
            if #available(iOS 13.0, *) {
                return UIColor.secondarySystemBackground
            } else {
                return UIColor.lightGray
            }
        }()

        let panel1 = UIView()
        panel1.backgroundColor = panelColor
        panel1.layer.cornerRadius = 12
        panel1.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel1)

        let panel2 = UIView()
        panel2.backgroundColor = panelColor
        panel2.layer.cornerRadius = 12
        panel2.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel2)

        let panel3 = UIView()
        panel3.backgroundColor = panelColor
        panel3.layer.cornerRadius = 12
        panel3.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel3)

        let p1Label = UILabel()
        p1Label.text = "Users Overview"
        p1Label.translatesAutoresizingMaskIntoConstraints = false
        panel1.addSubview(p1Label)

        let p2Label = UILabel()
        p2Label.text = "Reports"
        p2Label.translatesAutoresizingMaskIntoConstraints = false
        panel2.addSubview(p2Label)

        let p3Label = UILabel()
        p3Label.text = "Settings"
        p3Label.translatesAutoresizingMaskIntoConstraints = false
        panel3.addSubview(p3Label)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safe.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),

            panel1.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 24),
            panel1.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 20),
            panel1.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -20),
            panel1.heightAnchor.constraint(equalToConstant: 120),

            p1Label.centerXAnchor.constraint(equalTo: panel1.centerXAnchor),
            p1Label.centerYAnchor.constraint(equalTo: panel1.centerYAnchor),

            panel2.topAnchor.constraint(equalTo: panel1.bottomAnchor, constant: 16),
            panel2.leadingAnchor.constraint(equalTo: panel1.leadingAnchor),
            panel2.trailingAnchor.constraint(equalTo: panel1.trailingAnchor),
            panel2.heightAnchor.constraint(equalToConstant: 120),

            p2Label.centerXAnchor.constraint(equalTo: panel2.centerXAnchor),
            p2Label.centerYAnchor.constraint(equalTo: panel2.centerYAnchor),

            panel3.topAnchor.constraint(equalTo: panel2.bottomAnchor, constant: 16),
            panel3.leadingAnchor.constraint(equalTo: panel1.leadingAnchor),
            panel3.trailingAnchor.constraint(equalTo: panel1.trailingAnchor),
            panel3.heightAnchor.constraint(equalToConstant: 120),

            p3Label.centerXAnchor.constraint(equalTo: panel3.centerXAnchor),
            p3Label.centerYAnchor.constraint(equalTo: panel3.centerYAnchor),
        ])
    }
}