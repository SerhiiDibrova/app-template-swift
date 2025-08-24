package InvoiceReport

import UIKit

protocol OrdersRepo { }
protocol FillEntityMapper { }
protocol ExportService { }
protocol PrintService { }

protocol InvoiceListDelegate: AnyObject {
    func didRequestShowInvoiceDetail(invoiceId: String)
}

class InvoiceListViewController: UIViewController {
    private let ordersRepo: OrdersRepo
    private let fillEntityMapper: FillEntityMapper
    private let exportService: ExportService?
    private let printService: PrintService?
    weak var delegate: InvoiceListDelegate?

    init(ordersRepo: OrdersRepo,
         fillEntityMapper: FillEntityMapper,
         exportService: ExportService? = nil,
         printService: PrintService? = nil) {
        self.ordersRepo = ordersRepo
        self.fillEntityMapper = fillEntityMapper
        self.exportService = exportService
        self.printService = printService
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        self.title = "Invoices"

        let button = UIButton(type: .system)
        button.setTitle("Open Invoice INV-123", for: .normal)
        button.addTarget(self, action: #selector(openSampleInvoice), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(button)

        NSLayoutConstraint.activate([
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc private func openSampleInvoice() {
        simulateSelect(invoiceId: "INV-123")
    }

    func simulateSelect(invoiceId: String) {
        delegate?.didRequestShowInvoiceDetail(invoiceId: invoiceId)
    }
}

class InvoiceDetailViewController: UIViewController {
    private var invoiceId: String?

    init(invoiceId: String? = nil) {
        self.invoiceId = invoiceId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    func configure(invoiceId: String) {
        self.invoiceId = invoiceId
        updateUIForInvoice()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        self.title = "Invoice Detail"
        updateUIForInvoice()
    }

    private func updateUIForInvoice() {
        // Simple label to reflect current invoiceId
        view.subviews.forEach { $0.removeFromSuperview() }

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "Detail for invoice:\n\(invoiceId ?? "Unknown")"
        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

class InvoiceReportViewController: UIViewController, InvoiceListDelegate {
    private let ordersRepo: OrdersRepo
    private let fillEntityMapper: FillEntityMapper
    private let exportService: ExportService
    private let printService: PrintService

    private var listViewController: InvoiceListViewController?
    private var detailViewController: InvoiceDetailViewController?
    private var splitViewController: UISplitViewController?

    // For iPhone navigation
    private var phoneNavigationController: UINavigationController?

    private var isSplitConfigured: Bool = false
    private var lastSelectedInvoiceIdKey = "InvoiceReportLastSelectedInvoiceId"

    init(ordersRepo: OrdersRepo,
         fillEntityMapper: FillEntityMapper,
         exportService: ExportService,
         printService: PrintService) {
        self.ordersRepo = ordersRepo
        self.fillEntityMapper = fillEntityMapper
        self.exportService = exportService
        self.printService = printService
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        self.title = "Invoices"

        setupChildControllers()
        adaptLayoutForCurrentTraits()
    }

    private func setupChildControllers() {
        let listVC = InvoiceListViewController(ordersRepo: ordersRepo,
                                               fillEntityMapper: fillEntityMapper,
                                               exportService: exportService,
                                               printService: printService)
        listVC.delegate = self
        self.listViewController = listVC

        let detailVC = InvoiceDetailViewController()
        self.detailViewController = detailVC

        if traitCollection.userInterfaceIdiom == .pad {
            // iPad: use Split View embedded in this orchestrator
            let listNav = UINavigationController(rootViewController: listVC)
            let detailNav = UINavigationController(rootViewController: detailVC)

            let split: UISplitViewController
            if #available(iOS 14.0, *) {
                split = UISplitViewController(style: .doubleColumn)
            } else {
                split = UISplitViewController()
            }
            split.preferredDisplayMode = .allVisible
            if #available(iOS 14.0, *) {
                split.primaryColumnWidthFraction = 0.4
            }
            split.viewControllers = [listNav, detailNav]

            addChild(split)
            split.view.frame = view.bounds
            view.addSubview(split.view)
            split.didMove(toParent: self)

            self.splitViewController = split
            self.isSplitConfigured = true
        } else {
            // iPhone: standard navigation flow
            let nav = UINavigationController(rootViewController: listVC)
            addChild(nav)
            nav.view.frame = view.bounds
            view.addSubview(nav.view)
            nav.didMove(toParent: self)

            self.phoneNavigationController = nav
        }
        // Attempt restoration if available
        restoreLastSelectedInvoiceIfNeeded()
    }

    private func adaptLayoutForCurrentTraits() {
        // Handle runtime trait changes (e.g., size class changes)
        if traitCollection.userInterfaceIdiom == .pad {
            if !isSplitConfigured {
                // Configure split layout on demand if needed
                configureSplitForIpad()
            }
        } else {
            // Ensure phone layout uses navigation stack
            // If not configured yet, create a nav with the list
            if phoneNavigationController == nil {
                if let listVC = listViewController {
                    let nav = UINavigationController(rootViewController: listVC)
                    addChild(nav)
                    nav.view.frame = view.bounds
                    view.addSubview(nav.view)
                    nav.didMove(toParent: self)
                    self.phoneNavigationController = nav
                }
            }
        }
    }

    private func configureSplitForIpad() {
        // Reconfigure if needed when traits indicate iPad
        guard !isSplitConfigured else { return }
        if let currentSplit = splitViewController {
            // Already configured
            _ = currentSplit
            isSplitConfigured = true
            return
        }
        // Build a new split view from existing children
        if let listVC = listViewController, let detailVC = detailViewController {
            let listNav = UINavigationController(rootViewController: listVC)
            let detailNav = UINavigationController(rootViewController: detailVC)
            let split: UISplitViewController
            if #available(iOS 14.0, *) {
                split = UISplitViewController(style: .doubleColumn)
            } else {
                split = UISplitViewController()
            }
            split.preferredDisplayMode = .allVisible
            if #available(iOS 14.0, *) {
                split.primaryColumnWidthFraction = 0.4
            }
            split.viewControllers = [listNav, detailNav]

            addChild(split)
            split.view.frame = view.bounds
            view.addSubview(split.view)
            split.didMove(toParent: self)

            self.splitViewController = split
            self.isSplitConfigured = true
        }
    }

    func showInvoiceDetail(invoiceId: String) {
        // Persist last selected invoice
        saveLastSelectedInvoiceId(invoiceId)

        if isSplitConfigured {
            // iPad: update detail pane
            detailViewController?.configure(invoiceId: invoiceId)
        } else {
            // iPhone: push detail onto the phone navigation stack
            let detailVC = InvoiceDetailViewController(invoiceId: invoiceId)
            if let nav = phoneNavigationController {
                nav.pushViewController(detailVC, animated: true)
            } else if let root = self.parent {
                // Fallback: present in a new navigation controller
                let nav = UINavigationController(rootViewController: detailVC)
                root.present(nav, animated: true, completion: nil)
                self.phoneNavigationController = nav
            }
        }
    }

    func close() {
        // Dismiss or pop depending on presentation
        if let presenting = self.presentingViewController {
            presenting.dismiss(animated: true, completion: nil)
        } else if let nav = self.navigationController {
            if nav.viewControllers.first === self {
                // If this VC is root in the nav, dismiss if presented
                self.dismiss(animated: true, completion: nil)
            } else {
                nav.popViewController(animated: true)
            }
        } else {
            self.view.window?.rootViewController?.dismiss(animated: true, completion: nil)
        }
        teardownLifecycleObservers()
    }

    // Lifecycle & restoration
    private func saveLastSelectedInvoiceId(_ id: String) {
        UserDefaults.standard.set(id, forKey: lastSelectedInvoiceIdKey)
    }

    private func restoreLastSelectedInvoiceIfNeeded() {
        if let saved = UserDefaults.standard.string(forKey: lastSelectedInvoiceIdKey) {
            // Delay a bit to ensure UI is ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.showInvoiceDetail(invoiceId: saved)
            }
        }
    }

    private func teardownLifecycleObservers() {
        // Placeholder for removing observers if added in future
    }

    // Optional: Called by coordinator delegate
    func didRequestShowInvoiceDetail(invoiceId: String) {
        showInvoiceDetail(invoiceId: invoiceId)
    }

    // Lifecycle override to handle runtime changes
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        adaptLayoutForCurrentTraits()
    }
}

extension InvoiceReportViewController: InvoiceListDelegate {
    func didRequestShowInvoiceDetail(invoiceId: String) {
        showInvoiceDetail(invoiceId: invoiceId)
    }
}

class InvoiceReportCoordinator: NSObject {
    private let ordersRepo: OrdersRepo
    private let fillEntityMapper: FillEntityMapper
    private let exportService: ExportService
    private let printService: PrintService

    private weak var presentingViewController: UIViewController?
    private var invoiceReportViewController: InvoiceReportViewController?
    private var lifecycleObservers = [NSObjectProtocol]()

    init(ordersRepo: OrdersRepo,
         fillEntityMapper: FillEntityMapper,
         exportService: ExportService,
         printService: PrintService) {
        self.ordersRepo = ordersRepo
        self.fillEntityMapper = fillEntityMapper
        self.exportService = exportService
        self.printService = printService
        super.init()
    }

    deinit {
        teardownLifecycleObservers()
    }

    func start(from viewController: UIViewController) {
        presentingViewController = viewController

        let vc = InvoiceReportViewController(ordersRepo: ordersRepo,
                                           fillEntityMapper: fillEntityMapper,
                                           exportService: exportService,
                                           printService: printService)
        self.invoiceReportViewController = vc

        if let nav = viewController.navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            let nav = UINavigationController(rootViewController: vc)
            viewController.present(nav, animated: true, completion: nil)
        }

        registerLifecycleObservers()
    }

    func showInvoiceDetail(invoiceId: String) {
        invoiceReportViewController?.showInvoiceDetail(invoiceId: invoiceId)
    }

    func close() {
        if let vc = invoiceReportViewController {
            vc.close()
        }
        teardownLifecycleObservers()
    }

    // Lifecycle restoration & observers
    private func registerLifecycleObservers() {
        let willResign = NotificationCenter.default.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.teardownLifecycleObservers()
        }
        lifecycleObservers.append(willResign)
    }

    private func teardownLifecycleObservers() {
        for obs in lifecycleObservers {
            NotificationCenter.default.removeObserver(obs)
        }
        lifecycleObservers.removeAll()
    }
}