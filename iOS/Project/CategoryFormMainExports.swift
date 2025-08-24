import UIKit

public final class CategoryFormMainModuleBuilder {

    public static func build() -> UIViewController {
        return CategoryFormMainViewController()
    }

    public static func buildInNavigationController() -> UINavigationController {
        return UINavigationController(rootViewController: build())
    }
}

final class CategoryFormMainViewController: UIViewController {

    private var categoryNameTextField: UITextField?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        let titleLabel = UILabel()
        titleLabel.text = "Category Form Main"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let textField = UITextField()
        textField.placeholder = "Category name"
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        self.categoryNameTextField = textField

        let button = UIButton(type: .system)
        button.setTitle("Create Category", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(createCategoryTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [titleLabel, textField, button])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            textField.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    @objc private func createCategoryTapped() {
        guard let text = categoryNameTextField?.text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            presentAlert(title: "Error", message: "Please enter a category name.")
            return
        }
        presentAlert(title: "Category Created", message: "Category \"\(text)\" created.")
        categoryNameTextField?.text = ""
    }

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}