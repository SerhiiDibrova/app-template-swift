import UIKit
import CryptoKit

enum Role: Int, CustomStringConvertible {
    case admin = 0
    case manager = 1
    case viewer = 2

    var description: String {
        switch self {
        case .admin: return "Admin"
        case .manager: return "Manager"
        case .viewer: return "Viewer"
        }
    }
}

struct User {
    var id: UUID
    var username: String
    var passwordHash: String
    var role: Role
    var isActive: Bool
}

func hashPassword(_ password: String) -> String {
    let data = Data(password.utf8)
    let digest = SHA256.hash(data: data)
    return digest.map { String(format: "%02x", $0) }.joined()
}

protocol UsersRepo {
    func fetchAll() -> [User]
    func add(_ user: User)
    func update(_ user: User)
    func delete(_ user: User)
}

final class InMemoryUsersRepo: UsersRepo {
    private var users: [User] = []

    init() {
        let admin = User(id: UUID(), username: "admin", passwordHash: hashPassword("admin"), role: .admin, isActive: true)
        let manager = User(id: UUID(), username: "manager", passwordHash: hashPassword("manager"), role: .manager, isActive: true)
        let viewer = User(id: UUID(), username: "user", passwordHash: hashPassword("user"), role: .viewer, isActive: true)
        users = [admin, manager, viewer]
    }

    func fetchAll() -> [User] {
        return users
    }

    func add(_ user: User) {
        users.append(user)
    }

    func update(_ user: User) {
        if let idx = users.firstIndex(where: { $0.id == user.id }) {
            users[idx] = user
        }
    }

    func delete(_ user: User) {
        users.removeAll { $0.id == user.id }
    }
}

protocol FillEntity {
    func fill(with existingUser: User?) -> User
}

final class UserFillEntity: FillEntity {
    private let usernameField: UITextField
    private let passwordField: UITextField
    private let roleSegment: UISegmentedControl
    private let activeSwitch: UISwitch

    init(usernameField: UITextField, passwordField: UITextField, roleSegment: UISegmentedControl, activeSwitch: UISwitch) {
        self.usernameField = usernameField
        self.passwordField = passwordField
        self.roleSegment = roleSegment
        self.activeSwitch = activeSwitch
    }

    func fill(with existingUser: User?) -> User {
        let id = existingUser?.id ?? UUID()
        let username = usernameField.text ?? ""
        var passwordHash = existingUser?.passwordHash ?? ""
        if let pw = passwordField.text, !pw.isEmpty {
            passwordHash = hashPassword(pw)
        }
        let role = Role(rawValue: roleSegment.selectedSegmentIndex) ?? (existingUser?.role ?? .viewer)
        let isActive = activeSwitch.isOn
        return User(id: id, username: username, passwordHash: passwordHash, role: role, isActive: isActive)
    }
}

final class UserEditorViewController: UIViewController {
    private let currentUser: User
    private var editingUser: User
    private let onSave: (User) -> Void
    private let onDelete: ((User) -> Void)?

    private let isNew: Bool
    private var fillEntity: FillEntity?

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let usernameLabel = UILabel()
    private let usernameField = UITextField()

    private let passwordLabel = UILabel()
    private let passwordField = UITextField()

    private let roleLabel = UILabel()
    private let roleSegment = UISegmentedControl(items: ["Admin", "Manager", "Viewer"])

    private let activeLabel = UILabel()
    private let activeSwitch = UISwitch()

    private let deleteButton = UIButton(type: .system)

    init(user: User?, currentUser: User, onSave: @escaping (User) -> Void, onDelete: ((User) -> Void)? = nil) {
        self.currentUser = currentUser
        if let u = user {
            self.editingUser = u
            self.isNew = false
        } else {
            self.editingUser = User(id: UUID(), username: "", passwordHash: "", role: .viewer, isActive: true)
            self.isNew = true
        }
        self.onSave = onSave
        self.onDelete = onDelete
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        // fillEntity gets created after UI elements are wired
        populateUI()
        applyRBAC()
        configureNavigation()
    }

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor)
        ])

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -20)
        ])

        usernameLabel.text = "Username"
        usernameLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        usernameField.borderStyle = .roundedRect
        usernameField.autocapitalizationType = .none
        let usernameStack = UIStackView(arrangedSubviews: [usernameLabel, usernameField])
        usernameStack.axis = .vertical
        usernameStack.spacing = 6
        stack.addArrangedSubview(usernameStack)

        passwordLabel.text = "Password (hash will be stored)"
        passwordLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        passwordField.borderStyle = .roundedRect
        passwordField.isSecureTextEntry = true
        let passwordStack = UIStackView(arrangedSubviews: [passwordLabel, passwordField])
        passwordStack.axis = .vertical
        passwordStack.spacing = 6
        stack.addArrangedSubview(passwordStack)

        roleLabel.text = "Role"
        roleLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        roleSegment.selectedSegmentIndex = editingUser.role.rawValue
        let roleStack = UIStackView(arrangedSubviews: [roleLabel, roleSegment])
        roleStack.axis = .vertical
        roleStack.spacing = 6
        stack.addArrangedSubview(roleStack)

        activeLabel.text = "Active"
        activeLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        let activeRow = UIStackView(arrangedSubviews: [activeLabel, activeSwitch])
        activeRow.axis = .horizontal
        activeRow.spacing = 12
        activeRow.alignment = .center
        stack.addArrangedSubview(activeRow)

        deleteButton.setTitle("Delete", for: .normal)
        deleteButton.setTitleColor(.systemRed, for: .normal)
        deleteButton.addTarget(self, action: #selector(handleDelete), for: .touchUpInside)
        stack.addArrangedSubview(deleteButton)

        fillEntity = UserFillEntity(usernameField: usernameField, passwordField: passwordField, roleSegment: roleSegment, activeSwitch: activeSwitch)
    }

    private func populateUI() {
        usernameField.text = editingUser.username
        passwordField.text = ""
        roleSegment.selectedSegmentIndex = editingUser.role.rawValue
        activeSwitch.isOn = editingUser.isActive
    }

    private func applyRBAC() {
        switch currentUser.role {
        case .admin:
            usernameField.isEnabled = true
            passwordField.isEnabled = true
            roleSegment.isEnabled = true
            activeSwitch.isEnabled = true
            deleteButton.isHidden = isNew
            navigationItem.rightBarButtonItem?.isEnabled = true
            navigationItem.leftBarButtonItem?.isEnabled = true
        case .manager:
            usernameField.isEnabled = true
            passwordField.isEnabled = false
            roleSegment.isEnabled = false
            activeSwitch.isEnabled = true
            deleteButton.isHidden = true
            navigationItem.rightBarButtonItem?.isEnabled = true
            navigationItem.leftBarButtonItem?.isEnabled = true
        case .viewer:
            usernameField.isEnabled = false
            passwordField.isEnabled = false
            roleSegment.isEnabled = false
            activeSwitch.isEnabled = false
            deleteButton.isHidden = true
            navigationItem.rightBarButtonItem?.isEnabled = false
            navigationItem.leftBarButtonItem?.isEnabled = true
        }
    }

    private func configureNavigation() {
        title = isNew ? "New User" : "Edit User"
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        if currentUser.role == .admin || currentUser.id == editingUser.id {
            navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .done, target: self, action: #selector(save))
        }
    }

    @objc private func cancel() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func save() {
        guard let entity = fillEntity else { return }
        let updated = entity.fill(with: isNew ? nil : editingUser)
        onSave(updated)
        dismiss(animated: true, completion: nil)
    }

    @objc private func handleDelete() {
        onDelete?(editingUser)
        dismiss(animated: true, completion: nil)
    }
}

final class UserViewController: UIViewController {

    private let tableView = UITableView()
    private var users: [User] = []

    private let repo: UsersRepo
    private let currentUser: User

    init(repo: UsersRepo, currentUser: User) {
        self.repo = repo
        self.currentUser = currentUser
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Users"
        view.backgroundColor = .systemBackground
        setupTableView()
        setupNavigation()
        refreshUsers()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "UserCell")
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupNavigation() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addUser))
        navigationItem.title = "Users"
    }

    @objc private func addUser() {
        let editor = UserEditorViewController(user: nil, currentUser: currentUser, onSave: { [weak self] newUser in
            guard let self = self else { return }
            self.repo.add(newUser)
            self.refreshUsers()
        }, onDelete: nil)

        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true, completion: nil)
    }

    private func refreshUsers() {
        users = repo.fetchAll()
        tableView.reloadData()
    }
}

extension UserViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return users.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let user = users[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "UserCell") ?? UITableViewCell(style: .subtitle, reuseIdentifier: "UserCell")
        cell.textLabel?.text = "\(user.username) • \(user.role.description)"
        cell.detailTextLabel?.text = "Active: \(user.isActive ? "Yes" : "No")"
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let user = users[indexPath.row]
        let editor = UserEditorViewController(user: user, currentUser: currentUser, onSave: { [weak self] updatedUser in
            self?.repo.update(updatedUser)
            self?.refreshUsers()
        }, onDelete: { [weak self] toDelete in
            self?.repo.delete(toDelete)
            self?.refreshUsers()
        })

        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true, completion: nil)
    }
}