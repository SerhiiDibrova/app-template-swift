package com.example.usermodule

import UIKit

struct UserDomain {
    var id: String?
    var name: String
    var email: String
    var role: String
}

struct UserDTO {
    var id: String
    var name: String
    var email: String
    var role: String
}

protocol FillEntityMapper {
    func mapToDomain(name: String, email: String, role: String, id: String?) -> UserDomain
    func mapFromDomain(_ domain: UserDomain) -> UserDTO
}

protocol UsersRepo {
    func fetchAll(completion: @escaping ([UserDomain]) -> Void)
    func create(_ user: UserDomain, completion: @escaping (Bool) -> Void)
    func update(_ user: UserDomain, completion: @escaping (Bool) -> Void)
    func delete(_ id: String, completion: @escaping (Bool) -> Void)
}

protocol ShellInterface: AnyObject {
    var currentUserRole: String { get }
    func refreshKPI()
}

protocol ModuleLifecycle {
    func onModuleWillEnter()
    func onModuleWillExit()
}

class SubtitleTableViewCell: UITableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class UserModuleController: UIViewController, ModuleLifecycle, UITableViewDataSource, UITableViewDelegate {
    private let mapper: FillEntityMapper
    private let repo: UsersRepo
    private weak var shell: ShellInterface?

    private var tableView: UITableView!
    private var users: [UserDTO] = []
    private var isLoaded: Bool = false

    init(mapper: FillEntityMapper, repo: UsersRepo, shell: ShellInterface? = nil) {
        self.mapper = mapper
        self.repo = repo
        self.shell = shell
        super.init(nibName: nil, bundle: nil)
        self.title = NSLocalizedString("UserListTitle", comment: "Title for user list screen")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupTableView()
        applyPermissionsAndUI()
    }

    // MARK: - ModuleLifecycle

    func onModuleWillEnter() {
        if !isLoaded {
            isLoaded = true
        }
        fetchUsers()
    }

    func onModuleWillExit() {
        isLoaded = false
        users.removeAll()
        tableView?.reloadData()
    }

    // MARK: - UI Setup

    private func setupTableView() {
        tableView = UITableView(frame: view.bounds, style: .insetGrouped)
        tableView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(SubtitleTableViewCell.self, forCellReuseIdentifier: "UserCell")
        view.addSubview(tableView)
    }

    private func applyPermissionsAndUI() {
        let canCreate = canCreateUser()
        if canCreate {
            let createItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(didTapCreate))
            navigationItem.rightBarButtonItem = createItem
        } else {
            navigationItem.rightBarButtonItem = nil
        }

        let title = NSLocalizedString("UserListTitle", comment: "Title for user list screen")
        self.title = title
        tableView.reloadData()
    }

    // MARK: - Data Fetch

    private func fetchUsers() {
        repo.fetchAll { [weak self] domains in
            DispatchQueue.main.async {
                // Map domain objects to DTOs for UI
                let dtos: [UserDTO] = domains.map { domain in
                    if let strongSelf = self {
                        return strongSelf.mapper.mapFromDomain(domain)
                    } else {
                        // Fallback if self is deallocated
                        return UserDTO(
                            id: domain.id ?? "",
                            name: domain.name,
                            email: domain.email,
                            role: domain.role
                        )
                    }
                }
                self?.users = dtos
                self?.tableView.reloadData()
            }
        }
    }

    // MARK: - Actions

    @objc private func didTapCreate() {
        presentEditAlert(for: nil)
    }

    private func presentEditAlert(for user: UserDTO?) {
        let isNew = (user?.id ?? "").isEmpty
        let alertTitle = isNew ? NSLocalizedString("CreateUserTitle", comment: "Create user title") :
                                 NSLocalizedString("EditUserTitle", comment: "Edit user title")
        let alert = UIAlertController(title: alertTitle, message: nil, preferredStyle: .alert)

        alert.addTextField { textField in
            textField.placeholder = NSLocalizedString("NameField", comment: "Name placeholder")
            textField.text = user?.name
        }
        alert.addTextField { textField in
            textField.placeholder = NSLocalizedString("EmailField", comment: "Email placeholder")
            textField.keyboardType = .emailAddress
            textField.text = user?.email
        }
        alert.addTextField { textField in
            textField.placeholder = NSLocalizedString("RoleField", comment: "Role placeholder")
            textField.text = user?.role
        }

        alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: "Cancel"), style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: NSLocalizedString("Save", comment: "Save"), style: .default, handler: { [weak self] _ in
            guard let strongSelf = self else { return }
            guard let name = alert.textFields?[0].text,
                  let email = alert.textFields?[1].text,
                  let role = alert.textFields?[2].text else { return }

            let idForDomain: String? = (user?.id ?? "").isEmpty ? nil : user!.id
            let domain = strongSelf.mapper.mapToDomain(name: name, email: email, role: role, id: idForDomain)
            if (user?.id ?? "").isEmpty {
                strongSelf.repo.create(domain) { success in
                    DispatchQueue.main.async {
                        if success {
                            strongSelf.fetchUsers()
                            strongSelf.shell?.refreshKPI()
                        } else {
                            strongSelf.showError(message: NSLocalizedString("CreateUserFailed", comment: "Failed to create user"))
                        }
                    }
                }
            } else {
                strongSelf.repo.update(domain) { success in
                    DispatchQueue.main.async {
                        if success {
                            strongSelf.fetchUsers()
                            strongSelf.shell?.refreshKPI()
                        } else {
                            strongSelf.showError(message: NSLocalizedString("UpdateUserFailed", comment: "Failed to update user"))
                        }
                    }
                }
            }
        }))

        present(alert, animated: true, completion: nil)
    }

    private func deleteUser(_ user: UserDTO) {
        guard let id = user.id as String? else { return }
        repo.delete(id) { [weak self] success in
            DispatchQueue.main.async {
                if success {
                    self?.fetchUsers()
                    self?.shell?.refreshKPI()
                } else {
                    self?.showError(message: NSLocalizedString("DeleteUserFailed", comment: "Failed to delete user"))
                }
            }
        }
    }

    private func showError(message: String) {
        let alert = UIAlertController(title: NSLocalizedString("Error", comment: "Error title"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    // MARK: - Permissions

    private func canCreateUser() -> Bool {
        guard let role = shell?.currentUserRole else { return false }
        return role == "admin" || role == "editor" || role == "manager"
    }

    private func canEditUser() -> Bool {
        guard let role = shell?.currentUserRole else { return false }
        return role == "admin" || role == "editor" || role == "manager"
    }

    private func canDeleteUser() -> Bool {
        guard let role = shell?.currentUserRole else { return false }
        return role == "admin"
    }

    // MARK: - TableView Data Source

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if users.isEmpty {
            let label = UILabel(frame: tableView.bounds)
            label.text = NSLocalizedString("NoUsers", comment: "No users message")
            label.textAlignment = .center
            label.textColor = .secondaryLabel
            tableView.backgroundView = label
        } else {
            tableView.backgroundView = nil
        }
        return users.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let user = users[indexPath.row]
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "UserCell", for: indexPath) as? SubtitleTableViewCell else {
            return UITableViewCell(style: .subtitle, reuseIdentifier: "UserCell")
        }
        cell.textLabel?.text = user.name
        cell.detailTextLabel?.text = "\(user.email) • \(user.role)"
        cell.selectionStyle = .default
        return cell
    }

    // MARK: - TableView Delegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if canEditUser() {
            presentEditAlert(for: users[indexPath.row])
        }
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        let user = users[indexPath.row]
        var actions: [UIContextualAction] = []

        if canEditUser() {
            let editAction = UIContextualAction(style: .normal, title: NSLocalizedString("EditUser", comment: "Edit")) { [weak self] _, _, completion in
                self?.presentEditAlert(for: user)
                completion(true)
            }
            editAction.backgroundColor = .systemBlue
            actions.append(editAction)
        }

        if canDeleteUser() {
            let deleteAction = UIContextualAction(style: .destructive, title: NSLocalizedString("DeleteUser", comment: "Delete")) { [weak self] _, _, completion in
                self?.deleteUser(user)
                completion(true)
            }
            deleteAction.backgroundColor = .systemRed
            actions.append(deleteAction)
        }

        if actions.isEmpty {
            return nil
        } else {
            return UISwipeActionsConfiguration(actions: actions)
        }
    }
}