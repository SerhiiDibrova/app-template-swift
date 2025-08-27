package com.example.app
import UIKit

enum CardSize: Int {
    case small = 0
    case medium = 1
    case large = 2
}

extension Notification.Name {
    static let DisplaySettingsDidChange = Notification.Name("DisplaySettingsDidChange")
}

class DisplaySettings {
    static let shared = DisplaySettings()

    var density: Double {
        didSet { NotificationCenter.default.post(name: .DisplaySettingsDidChange, object: self) }
    }
    var fontSize: CGFloat {
        didSet { NotificationCenter.default.post(name: .DisplaySettingsDidChange, object: self) }
    }
    var cardSize: CardSize {
        didSet { NotificationCenter.default.post(name: .DisplaySettingsDidChange, object: self) }
    }

    private init() {
        self.density = 1.0
        self.fontSize = 14.0
        self.cardSize = .medium
    }
}

class DisplaySettingsViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    private let densityLabel = UILabel()
    private let densityStepper = UIStepper()

    private let fontSizeLabel = UILabel()
    private let fontSizeStepper = UIStepper()

    private let cardSizeSegmentedControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Small", "Medium", "Large"])
        sc.selectedSegmentIndex = CardSize.medium.rawValue
        return sc
    }()

    private let previewTitleLabel = UILabel()
    private let previewContainer = UIView()
    private var collectionView: UICollectionView!

    private var previewContainerHeightConstraint: NSLayoutConstraint?

    private var notificationObserver: NSObjectProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setupObservers()
        applyCurrentSettings()
    }

    deinit {
        if let observer = notificationObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    private func setupUI() {
        let mainStack = UIStackView()
        mainStack.axis = .vertical
        mainStack.spacing = 16
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        // Density Row
        let densityRow = UIStackView()
        densityRow.axis = .horizontal
        densityRow.spacing = 12
        densityRow.alignment = .center
        densityRow.translatesAutoresizingMaskIntoConstraints = false

        densityLabel.font = UIFont.systemFont(ofSize: 14)
        densityLabel.text = "Density: 1.00"
        densityLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)

        densityStepper.minimumValue = 0.5
        densityStepper.maximumValue = 1.5
        densityStepper.stepValue = 0.1
        densityStepper.addTarget(self, action: #selector(densityChanged(_:)), for: .valueChanged)

        densityRow.addArrangedSubview(densityLabel)
        densityRow.addArrangedSubview(densityStepper)

        // Font Size Row
        let fontRow = UIStackView()
        fontRow.axis = .horizontal
        fontRow.spacing = 12
        fontRow.alignment = .center
        fontRow.translatesAutoresizingMaskIntoConstraints = false

        fontSizeLabel.font = UIFont.systemFont(ofSize: 14)
        fontSizeLabel.text = "Font Size: 14"
        fontSizeLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)

        fontSizeStepper.minimumValue = 12
        fontSizeStepper.maximumValue = 22
        fontSizeStepper.stepValue = 1
        fontSizeStepper.addTarget(self, action: #selector(fontSizeChanged(_:)), for: .valueChanged)

        fontRow.addArrangedSubview(fontSizeLabel)
        fontRow.addArrangedSubview(fontSizeStepper)

        // Card Size Row
        let cardSizeRow = UIStackView()
        cardSizeRow.axis = .horizontal
        cardSizeRow.spacing = 12
        cardSizeRow.alignment = .center
        cardSizeRow.translatesAutoresizingMaskIntoConstraints = false

        cardSizeSegmentedControl.addTarget(self, action: #selector(cardSizeChanged(_:)), for: .valueChanged)

        cardSizeRow.addArrangedSubview(cardSizeSegmentedControl)

        // Preview Title
        previewTitleLabel.text = "Preview"
        previewTitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        previewTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        // Preview Container
        previewContainer.layer.borderColor = UIColor.lightGray.cgColor
        previewContainer.layer.borderWidth = 1
        previewContainer.layer.cornerRadius = 8
        previewContainer.translatesAutoresizingMaskIntoConstraints = false
        previewContainer.clipsToBounds = true

        // CollectionView for preview
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 8
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = UIColor.clear
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(PreviewCardCell.self, forCellWithReuseIdentifier: PreviewCardCell.reuseIdentifier)

        // Assemble
        mainStack.addArrangedSubview(densityRow)
        mainStack.addArrangedSubview(fontRow)
        mainStack.addArrangedSubview(cardSizeRow)
        mainStack.addArrangedSubview(previewTitleLabel)
        mainStack.addArrangedSubview(previewContainer)

        // Preview container content
        previewContainer.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: previewContainer.topAnchor, constant: 8),
            collectionView.bottomAnchor.constraint(equalTo: previewContainer.bottomAnchor, constant: -8),
            collectionView.leadingAnchor.constraint(equalTo: previewContainer.leadingAnchor, constant: 8),
            collectionView.trailingAnchor.constraint(equalTo: previewContainer.trailingAnchor, constant: -8),
        ])

        // Height constraint for container
        previewContainerHeightConstraint = previewContainer.heightAnchor.constraint(equalToConstant: 200)
        previewContainerHeightConstraint?.isActive = true
    }

    private func setupObservers() {
        notificationObserver = NotificationCenter.default.addObserver(forName: .DisplaySettingsDidChange, object: nil, queue: .main) { [weak self] _ in
            self?.applyCurrentSettings()
        }
    }

    private func applyCurrentSettings() {
        updateUIFromSettings()
        updatePreview()
    }

    private func updateUIFromSettings() {
        let settings = DisplaySettings.shared

        densityLabel.text = String(format: "Density: %.2f", settings.density)
        densityStepper.value = settings.density

        fontSizeLabel.text = String(format: "Font Size: %.0f", settings.fontSize)
        fontSizeStepper.value = Double(settings.fontSize)

        cardSizeSegmentedControl.selectedSegmentIndex = settings.cardSize.rawValue
    }

    @objc private func densityChanged(_ sender: UIStepper) {
        DisplaySettings.shared.density = sender.value
        updatePreview()
    }

    @objc private func fontSizeChanged(_ sender: UIStepper) {
        DisplaySettings.shared.fontSize = CGFloat(sender.value)
        updatePreview()
    }

    @objc private func cardSizeChanged(_ sender: UISegmentedControl) {
        if let newSize = CardSize(rawValue: sender.selectedSegmentIndex) {
            DisplaySettings.shared.cardSize = newSize
            updatePreview()
        }
    }

    private func updatePreview() {
        collectionView.reloadData()
        DispatchQueue.main.async { [weak self] in
            self?.updatePreviewContainerHeight()
        }
    }

    private func updatePreviewContainerHeight() {
        let height = collectionView.collectionViewLayout.collectionViewContentSize.height
        let minHeight: CGFloat = 120
        previewContainerHeightConstraint?.constant = max(height + 16, minHeight)
        view.layoutIfNeeded()
    }

    // MARK: - UICollectionViewDataSource

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 12
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PreviewCardCell.reuseIdentifier, for: indexPath) as? PreviewCardCell else {
            return UICollectionViewCell()
        }
        let fontSize = DisplaySettings.shared.fontSize
        let density = CGFloat(DisplaySettings.shared.density)
        cell.configure(fontSize: fontSize, density: density)
        return cell
    }

    // MARK: - UICollectionViewDelegateFlowLayout

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cardHeight: CGFloat
        switch DisplaySettings.shared.cardSize {
        case .small: cardHeight = 90
        case .medium: cardHeight = 130
        case .large: cardHeight = 170
        }

        let density = CGFloat(DisplaySettings.shared.density)
        let spacing: CGFloat = 8 * density
        let availableWidth = collectionView.bounds.width - collectionView.contentInset.left - collectionView.contentInset.right
        let itemWidth = cardHeight
        let columns = max(1, Int(floor((availableWidth + spacing) / (itemWidth + spacing))))
        let width = (availableWidth - (CGFloat(columns - 1) * spacing)) / CGFloat(columns)
        return CGSize(width: width, height: cardHeight)
    }
}

class PreviewCardCell: UICollectionViewCell {
    static let reuseIdentifier = "PreviewCardCell"

    private let cardView = UIView()
    private let stack = UIStackView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(cardView)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.layer.cornerRadius = 8
        cardView.backgroundColor = UIColor.secondarySystemBackground
        cardView.layer.borderWidth = 0.5
        cardView.layer.borderColor = UIColor.separator.cgColor

        cardView.addSubview(stack)
        stack.axis = .vertical
        stack.alignment = .center
        stack.distribution = .fill
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.text = "Sample Item"
        titleLabel.textAlignment = .center
        subtitleLabel.text = "Preview"
        subtitleLabel.textAlignment = .center

        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stack.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: cardView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(fontSize: CGFloat, density: CGFloat) {
        titleLabel.font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        subtitleLabel.font = UIFont.systemFont(ofSize: fontSize * 0.8)
        // Density could influence color or padding in a more advanced implementation
        let inset = max(0, 2 * density)
        titleLabel.textInsets = UIEdgeInsets(top: inset, left: inset, bottom: inset, right: inset)
    }
}

// Extension to allow using text insets on UILabel (no-op for simplicity)
extension UILabel {
    var textInsets: UIEdgeInsets {
        get { return .zero }
        set { /* no-op placeholder for potential future customization */ }
    }
}