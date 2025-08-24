import UIKit
import OSLog

class StartViewController: UIViewController {

    // MARK: - UI Components

    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.textAlignment = .center
        lbl.font = UIFont.boldSystemFont(ofSize: 24)
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let subtitleLabel: UILabel = {
        let lbl = UILabel()
        lbl.textAlignment = .center
        lbl.font = UIFont.systemFont(ofSize: 16)
        lbl.numberOfLines = 0
        lbl.textColor = .secondaryLabel
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let statusLabel: UILabel = {
        let lbl = UILabel()
        lbl.textAlignment = .center
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.numberOfLines = 1
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let subStatusLabel: UILabel = {
        let lbl = UILabel()
        lbl.textAlignment = .center
        lbl.font = UIFont.systemFont(ofSize: 12)
        lbl.numberOfLines = 0
        lbl.textColor = .secondaryLabel
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let progressView: GradientProgressView = {
        let pv = GradientProgressView()
        pv.translatesAutoresizingMaskIntoConstraints = false
        pv.layer.cornerRadius = 6
        pv.clipsToBounds = true
        return pv
    }()

    private let legalLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 11)
        lbl.textColor = .secondaryLabel
        lbl.textAlignment = .right
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    // MARK: - Bootstrap Integration

    private let startupContext: StartupContext
    private let mainShellFactory: MainShellFactory
    private var bootstrapCoordinator: BootstrapCoordinator?

    private var bootstrapDidStart = false

    // MARK: - Initialization

    init(startupContext: StartupContext, mainShellFactory: MainShellFactory) {
        self.startupContext = startupContext
        self.mainShellFactory = mainShellFactory
        super.init(nibName: nil, bundle: nil)
        self.bootstrapCoordinator = BootstrapCoordinator(context: startupContext)
        self.bootstrapCoordinator?.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        buildUI()
        localizeUI()
        setupCancellationUIIfNeeded()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Start bootstrap workflow once the view is visible
        if !bootstrapDidStart {
            bootstrapDidStart = true
            kickOffBootstrap()
        }
    }

    deinit {
        bootstrapCoordinator?.delegate = nil
        bootstrapCoordinator = nil
        log("StartViewController deinitialized.")
    }

    // MARK: - UI Setup

    private func buildUI() {
        let mainStack = UIStackView(arrangedSubviews: [
            logoImageView,
            titleLabel,
            subtitleLabel,
            statusLabel,
            progressView,
            subStatusLabel
        ])
        mainStack.axis = .vertical
        mainStack.alignment = .center
        mainStack.spacing = 12
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStack)
        view.addSubview(legalLabel)

        // Logo constraints
        NSLayoutConstraint.activate([
            logoImageView.widthAnchor.constraint(equalToConstant: 128),
            logoImageView.heightAnchor.constraint(equalToConstant: 128)
        ])

        // Stack constraints
        NSLayoutConstraint.activate([
            mainStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            mainStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            mainStack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            mainStack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])

        // Progress view height
        NSLayoutConstraint.activate([
            progressView.heightAnchor.constraint(equalToConstant: 12),
            progressView.leadingAnchor.constraint(equalTo: mainStack.leadingAnchor),
            progressView.trailingAnchor.constraint(equalTo: mainStack.trailingAnchor)
        ])

        // Legal label constraints (bottom-right)
        NSLayoutConstraint.activate([
            legalLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            legalLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        ])
    }

    private func localizeUI() {
        titleLabel.text = NSLocalizedString("Product_Title", comment: "Product name")
        subtitleLabel.text = NSLocalizedString("Product_Subtitle", comment: "Product subtitle")
        statusLabel.text = NSLocalizedString("Status_Initializing", comment: "Bootstrap status initial text")
        subStatusLabel.text = "" // optional line can be bound later
        legalLabel.text = NSLocalizedString("Legal_Credit", comment: "Legal or credits text")
        logoImageView.image = UIImage(named: "BrandLogo")
    }

    // MARK: - Bootstrap Control

    private func kickOffBootstrap() {
        log("Starting bootstrap sequence.")
        bootstrapCoordinator?.startBootstrap()
    }

    // MARK: - UI Helpers

    func updateStatus(text: String, progress: Float) {
        DispatchQueue.main.async { [weak self] in
            self?.statusLabel.text = text
            self?.progressView.progress = progress
        }
    }

    func updateSubStatus(_ text: String) {
        DispatchQueue.main.async { [weak self] in
            self?.subStatusLabel.text = text
        }
    }

    // MARK: - Transition

    private func transitionToMainShell(_ mainShellViewController: UIViewController) {
        DispatchQueue.main.async { [weak self] in
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first else {
                self?.present(mainShellViewController, animated: true, completion: nil)
                return
            }
            window.rootViewController = mainShellViewController
            window.makeKeyAndVisible()
        }
    }

    // MARK: - Error Handling

    private func presentError(_ message: String) {
        let alert = UIAlertController(title: NSLocalizedString("Error_Title", comment: "Error title"),
                                      message: message,
                                      preferredStyle: .alert)

        let retryTitle = NSLocalizedString("Retry", comment: "Retry action")
        let cancelTitle = NSLocalizedString("Cancel", comment: "Cancel action")

        alert.addAction(UIAlertAction(title: retryTitle, style: .default, handler: { [weak self] _ in
            self?.log("Retry bootstrap.")
            self?.kickOffBootstrap()
        }))

        alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel, handler: { [weak self] _ in
            self?.handleBootstrapCancelled()
        }))

        present(alert, animated: true, completion: nil)
    }

    private func handleBootstrapCancelled() {
        log("Bootstrap cancelled by user.")
        // Reset bootstrap state and UI
        self.bootstrapCoordinator?.delegate = nil
        self.bootstrapCoordinator = BootstrapCoordinator(context: startupContext)
        self.bootstrapCoordinator?.delegate = self
        self.bootstrapDidStart = false
        self.updateStatus(text: NSLocalizedString("Status_Initializing", comment: "Bootstrap status initial text"), progress: 0)
    }

    // MARK: - Cancellation UI

    private func setupCancellationUIIfNeeded() {
        // Optional cancellation control in UI (top-right)
        if navigationController != nil {
            let cancelItem = UIBarButtonItem(title: NSLocalizedString("Cancel", comment: "Cancel action"),
                                             style: .plain,
                                             target: self,
                                             action: #selector(cancelBootstrap))
            navigationItem.rightBarButtonItem = cancelItem
        }
    }

    @objc private func cancelBootstrap() {
        bootstrapCoordinator?.cancelBootstrap()
        handleBootstrapCancelled()
    }

    // MARK: - Error helpers

    private func sanitizeErrorMessage(_ error: Error) -> String {
        // Do not reveal internal error details; present a generic message
        return NSLocalizedString("Bootstrap_Error_Generic", comment: "Generic bootstrap error")
    }

    // MARK: - Lightweight Logger

    private func log(_ message: String) {
        let log = OSLog(subsystem: Bundle.main.bundleIdentifier ?? "com.example.app", category: "Bootstrap")
        os_log("%{public}@", log: log, type: .info, message)
    }
}

// MARK: - GradientProgressView

class GradientProgressView: UIView {

    private let trackView = UIView()
    private let fillView = UIView()
    private var widthConstraint: NSLayoutConstraint?
    private var progressValue: Float = 0.0

    private let gradientLayer = CAGradientLayer()

    var progress: Float {
        get { return progressValue }
        set {
            let clamped = max(0.0, min(1.0, newValue))
            progressValue = clamped
            updateWidthConstraint(for: clamped)
        }
    }

    init() {
        super.init(frame: .zero)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false

        trackView.translatesAutoresizingMaskIntoConstraints = false
        trackView.backgroundColor = UIColor(white: 0.9, alpha: 1.0)
        trackView.layer.cornerRadius = 6
        trackView.clipsToBounds = true

        fillView.translatesAutoresizingMaskIntoConstraints = false
        fillView.layer.cornerRadius = 6
        fillView.clipsToBounds = true

        gradientLayer.colors = [
            UIColor.systemBlue.cgColor,
            UIColor.systemTeal.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)

        fillView.layer.addSublayer(gradientLayer)

        addSubview(trackView)
        trackView.addSubview(fillView)

        NSLayoutConstraint.activate([
            trackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            trackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            trackView.topAnchor.constraint(equalTo: topAnchor),
            trackView.bottomAnchor.constraint(equalTo: bottomAnchor),

            fillView.leadingAnchor.constraint(equalTo: trackView.leadingAnchor),
            fillView.topAnchor.constraint(equalTo: trackView.topAnchor),
            fillView.bottomAnchor.constraint(equalTo: trackView.bottomAnchor)
        ])

        // Initial width constraint (0 progress)
        widthConstraint = fillView.widthAnchor.constraint(equalTo: trackView.widthAnchor, multiplier: 0.0)
        widthConstraint?.isActive = true
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = fillView.bounds
    }

    private func updateWidthConstraint(for progress: Float) {
        let clamped = max(0.0, min(1.0, progress))
        if let w = widthConstraint {
            w.isActive = false
            widthConstraint = fillView.widthAnchor.constraint(equalTo: trackView.widthAnchor, multiplier: CGFloat(clamped))
            widthConstraint?.isActive = true
            setNeedsLayout()
            layoutIfNeeded()
        } else {
            widthConstraint = fillView.widthAnchor.constraint(equalTo: trackView.widthAnchor, multiplier: CGFloat(clamped))
            widthConstraint?.isActive = true
            setNeedsLayout()
            layoutIfNeeded()
        }
    }
}