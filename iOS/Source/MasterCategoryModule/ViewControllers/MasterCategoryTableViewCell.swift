import UIKit

struct MasterCategoryUIModel {
    let productName: String
    let brandName: String
    let vendorName: String
    let thirdCategoryName: String
    let secondCategoryName: String
    let mainCategoryName: String
}

final class MasterCategoryTableViewCell: UITableViewCell {

    static let reuseIdentifier = "MasterCategoryTableViewCell"

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsHorizontalScrollIndicator = true
        sv.showsVerticalScrollIndicator = false
        sv.contentInsetAdjustmentBehavior = .never
        return sv
    }()

    private let contentStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.alignment = .fill
        sv.distribution = .fill
        sv.spacing = 12
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private let productNameLabel = UILabel()
    private let brandNameLabel = UILabel()
    private let vendorNameLabel = UILabel()
    private let thirdCategoryLabel = UILabel()
    private let secondCategoryLabel = UILabel()
    private let mainCategoryLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        [productNameLabel, brandNameLabel, vendorNameLabel, thirdCategoryLabel, secondCategoryLabel, mainCategoryLabel].forEach { label in
            label.translatesAutoresizingMaskIntoConstraints = false
            label.numberOfLines = 1
            label.textAlignment = .left
            label.lineBreakMode = .byTruncatingTail
            label.textColor = UIColor.label
            label.font = UIFont.preferredFont(forTextStyle: .body)
            label.isAccessibilityElement = true
        }

        contentStackView.addArrangedSubview(productNameLabel)
        contentStackView.addArrangedSubview(brandNameLabel)
        contentStackView.addArrangedSubview(vendorNameLabel)
        contentStackView.addArrangedSubview(thirdCategoryLabel)
        contentStackView.addArrangedSubview(secondCategoryLabel)
        contentStackView.addArrangedSubview(mainCategoryLabel)

        scrollView.addSubview(contentStackView)
        contentView.addSubview(scrollView)

        let padding: CGFloat = 8.0
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            scrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding),
            scrollView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: padding),
            scrollView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -padding),

            contentStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 0),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: 0),
            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),

            contentStackView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        ])

        let columnWidth: CGFloat = 200.0
        productNameLabel.widthAnchor.constraint(equalToConstant: columnWidth).isActive = true
        brandNameLabel.widthAnchor.constraint(equalToConstant: columnWidth).isActive = true
        vendorNameLabel.widthAnchor.constraint(equalToConstant: columnWidth).isActive = true
        thirdCategoryLabel.widthAnchor.constraint(equalToConstant: columnWidth).isActive = true
        secondCategoryLabel.widthAnchor.constraint(equalToConstant: columnWidth).isActive = true
        mainCategoryLabel.widthAnchor.constraint(equalToConstant: columnWidth).isActive = true
    }

    func configure(with model: MasterCategoryUIModel) {
        productNameLabel.text = model.productName
        brandNameLabel.text = model.brandName
        vendorNameLabel.text = model.vendorName
        thirdCategoryLabel.text = model.thirdCategoryName
        secondCategoryLabel.text = model.secondCategoryName
        mainCategoryLabel.text = model.mainCategoryName

        productNameLabel.accessibilityLabel = "Product Name: \(model.productName)"
        brandNameLabel.accessibilityLabel = "Brand Name: \(model.brandName)"
        vendorNameLabel.accessibilityLabel = "Vendor Name: \(model.vendorName)"
        thirdCategoryLabel.accessibilityLabel = "Third Category Name: \(model.thirdCategoryName)"
        secondCategoryLabel.accessibilityLabel = "Second Category Name: \(model.secondCategoryName)"
        mainCategoryLabel.accessibilityLabel = "Main Category Name: \(model.mainCategoryName)"
    }
}