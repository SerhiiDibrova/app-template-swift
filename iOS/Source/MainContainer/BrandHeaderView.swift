import UIKit

class BrandHeaderView: UIView {

    private let imageView: UIImageView = UIImageView()
    private let titleLabel: UILabel = UILabel()

    private var currentImageName: String?

    static let headerHeight: CGFloat = 100.0
    static let imageSize: CGFloat = 64.0
    static let imageLeading: CGFloat = 16.0
    static let titleLeading: CGFloat = 12.0
    static let contentRightPadding: CGFloat = 8.0

    init(title: String? = nil, imageName: String? = nil) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        setupSubviews()
        setTitle(title)
        refreshBrandImage(named: imageName)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.isAccessibilityElement = true
        imageView.accessibilityLabel = "Brand Logo"

        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.numberOfLines = 1
        titleLabel.isAccessibilityElement = true
        titleLabel.accessibilityLabel = "Brand Title"

        addSubview(imageView)
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: BrandHeaderView.headerHeight),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: BrandHeaderView.imageLeading),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: BrandHeaderView.imageSize),
            imageView.heightAnchor.constraint(equalToConstant: BrandHeaderView.imageSize),
            titleLabel.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: BrandHeaderView.titleLeading),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -BrandHeaderView.contentRightPadding)
        ])
    }

    public func setTitle(_ title: String?) {
        self.titleLabel.text = title
        self.titleLabel.isHidden = (title == nil || title?.isEmpty == true)
        if let t = title, !t.isEmpty {
            titleLabel.accessibilityLabel = "Brand Title: \(t)"
        } else {
            titleLabel.accessibilityLabel = "Brand Title"
        }
    }

    public func refreshBrandImage(named imageName: String?) {
        currentImageName = imageName
        if let name = imageName, let image = UIImage(named: name) {
            imageView.image = image
        } else {
            imageView.image = nil
        }
        if let name = imageName {
            imageView.accessibilityLabel = "Brand Logo: \(name)"
        } else {
            imageView.accessibilityLabel = "Brand Logo"
        }
        setNeedsLayout()
    }

    public func refreshLocalizationResources() {
        refreshBrandImage(named: currentImageName)
    }
}