import UIKit

struct MakeSale {
    let amount: Double
    let items: [String]
}

protocol MakeSaleRepository {
    func saveSale(_ sale: MakeSale, completion: @escaping (Result<Void, Error>) -> Void)
}

class DefaultMakeSaleRepository: MakeSaleRepository {
    func saveSale(_ sale: MakeSale, completion: @escaping (Result<Void, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
            completion(.success(()))
        }
    }
}

class MakeSaleViewModel {
    private let repository: MakeSaleRepository
    var onFinish: ((Result<Void, Error>) -> Void)?

    init(repository: MakeSaleRepository) {
        self.repository = repository
    }

    func saveSale(_ sale: MakeSale) {
        repository.saveSale(sale) { [weak self] result in
            self?.onFinish?(result)
        }
    }
}

class MakeSaleViewController: UIViewController {
    private let viewModel: MakeSaleViewModel

    private let amountTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Amount", comment: "Amount placeholder")
        tf.borderStyle = .roundedRect
        tf.keyboardType = .decimalPad
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.accessibilityLabel = NSLocalizedString("Amount input", comment: "Accessibility label for amount input")
        return tf
    }()

    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Save", comment: "Save button"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.accessibilityLabel = NSLocalizedString("Save sale", comment: "Accessibility label for save button")
        return btn
    }()

    private let cancelButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Cancel", comment: "Cancel button"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.accessibilityLabel = NSLocalizedString("Cancel", comment: "Accessibility label for cancel button")
        return btn
    }()

    init(viewModel: MakeSaleViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        self.title = NSLocalizedString("Make Sale", comment: "Make Sale screen title")

        view.addSubview(amountTextField)
        view.addSubview(saveButton)
        view.addSubview(cancelButton)

        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            amountTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            amountTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            amountTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            amountTextField.heightAnchor.constraint(equalToConstant: 44),

            saveButton.topAnchor.constraint(equalTo: amountTextField.bottomAnchor, constant: 20),
            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            cancelButton.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 12),
            cancelButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    @objc private func saveTapped() {
        let amountText = amountTextField.text ?? ""
        guard let amount = Double(amountText), amount > 0 else {
            showInvalidAmountAlert()
            return
        }
        let sale = MakeSale(amount: amount, items: ["General"])
        viewModel.saveSale(sale)
    }

    @objc private func cancelTapped() {
        if let nav = navigationController {
            if nav.viewControllers.first === self {
                nav.dismiss(animated: true, completion: nil)
            } else {
                nav.popViewController(animated: true)
            }
        } else {
            dismiss(animated: true, completion: nil)
        }
    }

    private func showInvalidAmountAlert() {
        let title = NSLocalizedString("Invalid amount", comment: "Alert title for invalid amount")
        let message = NSLocalizedString("Please enter a valid positive amount.", comment: "Alert message for invalid amount")
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

class MakeSaleCoordinator {
    private let repository: MakeSaleRepository

    init(repository: MakeSaleRepository = DefaultMakeSaleRepository()) {
        self.repository = repository
    }

    func start(from viewController: UIViewController, onFinish: ((Bool) -> Void)? = nil) {
        let vm = MakeSaleViewModel(repository: repository)
        let vc = MakeSaleViewController(viewModel: vm)

        vm.onFinish = { [weak self, weak vc] result in
            guard let self = self, let vc = vc else { return }
            switch result {
            case .success:
                onFinish?(true)
            case .failure:
                onFinish?(false)
            }
            self.dismiss(viewController: vc)
        }

        present(from: viewController, viewControllerToPresent: vc)
    }

    private func present(from parent: UIViewController, viewControllerToPresent: UIViewController) {
        if let nav = parent as? UINavigationController {
            nav.pushViewController(viewControllerToPresent, animated: true)
        } else if let nav = parent.navigationController {
            nav.pushViewController(viewControllerToPresent, animated: true)
        } else {
            let navController = UINavigationController(rootViewController: viewControllerToPresent)
            parent.present(navController, animated: true, completion: nil)
        }
    }

    private func dismiss(viewController: UIViewController) {
        if let nav = viewController.navigationController {
            if nav.viewControllers.first === viewController {
                nav.dismiss(animated: true, completion: nil)
            } else {
                nav.popViewController(animated: true)
            }
        } else {
            viewController.dismiss(animated: true, completion: nil)
        }
    }
}