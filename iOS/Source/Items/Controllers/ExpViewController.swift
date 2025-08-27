import UIKit

public struct ExpBlockModel {
    public let id: String
    public let title: String
    public let detail: String?
    
    public init(id: String, title: String, detail: String?) {
        self.id = id
        self.title = title
        self.detail = detail
    }
}

public protocol ExpDataProvider: AnyObject {
    func fetchBlocks() -> [ExpBlockModel]
}

public final class ExpViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let headerLabel = UILabel()
    private let stackView = UIStackView()
    
    private var blocks: [ExpBlockModel] = []
    public weak var dataProvider: ExpDataProvider?
    
    public init() {
        super.init(nibName: nil, bundle: nil)
        self.title = NSLocalizedString("exp_title", comment: "Expansion")
        self.modalPresentationCapturesStatusBarAppearance = true
    }
    
    required public init?(coder: NSCoder) {
        super.init(coder: coder)
        self.title = NSLocalizedString("exp_title", comment: "Expansion")
        self.modalPresentationCapturesStatusBarAppearance = true
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        loadBlocks()
    }
    
    private func setupUI() {
        // Header
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.numberOfLines = 0
        headerLabel.font = UIFont.preferredFont(forTextStyle: .largeTitle)
        headerLabel.textColor = .label
        headerLabel.text = NSLocalizedString("exp_title", comment: "Expansion")
        headerLabel.isAccessibilityElement = true
        headerLabel.accessibilityLabel = headerLabel.text
        headerLabel.accessibilityTraits = .header
        headerLabel.accessibilityIdentifier = "exp_header_title"
        
        // Scroll structure
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Stack
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add to content
        contentView.addSubview(headerLabel)
        contentView.addSubview(stackView)
        
        // Constraints
        NSLayoutConstraint.activate([
            // ScrollView fills safe area
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content size
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            // Header
            headerLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            headerLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            headerLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Stack
            stackView.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 12),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -16)
        ])
    }
    
    private func loadBlocks() {
        if let provider = dataProvider {
            blocks = provider.fetchBlocks()
        } else {
            blocks = defaultBlocks()
        }
        for block in blocks {
            let blockView = makeBlockView(for: block)
            stackView.addArrangedSubview(blockView)
        }
    }
    
    private func defaultBlocks() -> [ExpBlockModel] {
        return [
            ExpBlockModel(
                id: "intro",
                title: NSLocalizedString("exp_block_intro_title", comment: "Intro"),
                detail: NSLocalizedString("exp_block_intro_detail", comment: "Intro detail")
            ),
            ExpBlockModel(
                id: "features",
                title: NSLocalizedString("exp_block_features_title", comment: "Features"),
                detail: NSLocalizedString("exp_block_features_detail", comment: "Features detail")
            ),
            ExpBlockModel(
                id: "getting_started",
                title: NSLocalizedString("exp_block_getting_started_title", comment: "Getting started"),
                detail: NSLocalizedString("exp_block_getting_started_detail", comment: "Getting started detail")
            )
        ]
    }
    
    private func makeBlockView(for model: ExpBlockModel) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.layer.cornerRadius = 10
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.separator.cgColor
        container.backgroundColor = UIColor.secondarySystemBackground
        
        var topAnchor = container.topAnchor
        let topPadding: CGFloat = 12
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        titleLabel.text = model.title
        titleLabel.numberOfLines = 0
        
        container.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: topPadding),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12)
        ])
        
        var bottomConstraint: NSLayoutConstraint
        
        if let detail = model.detail {
            let detailLabel = UILabel()
            detailLabel.translatesAutoresizingMaskIntoConstraints = false
            detailLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
            detailLabel.textColor = .secondaryLabel
            detailLabel.text = detail
            detailLabel.numberOfLines = 0
            
            container.addSubview(detailLabel)
            NSLayoutConstraint.activate([
                detailLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
                detailLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
                detailLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
                detailLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
            ])
            bottomConstraint = detailLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        } else {
            bottomConstraint = titleLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
            bottomConstraint.isActive = true
        }
        
        container.isAccessibilityElement = true
        if let detail = model.detail {
            container.accessibilityLabel = "\(model.title). \(detail)"
        } else {
            container.accessibilityLabel = model.title
        }
        container.accessibilityTraits = .staticText
        container.accessibilityIdentifier = "exp_block_\(model.id)"
        
        // Activate the bottom constraint if detail exists
        if model.detail != nil {
            bottomConstraint.isActive = true
        }
        
        return container
    }
    
    deinit {
        // Ensure no strong references held
    }
}