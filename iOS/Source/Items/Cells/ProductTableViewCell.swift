import UIKit

class ProductTableViewCell: UITableViewCell {
    static let reuseIdentifier = "ProductTableViewCell"

    @IBOutlet weak var productNameLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var stockLabel: UILabel!
    @IBOutlet weak var brandLabel: UILabel!
    @IBOutlet weak var categoryStackView: UIStackView!

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        productNameLabel.text = nil
        priceLabel.text = nil
        stockLabel.text = nil
        brandLabel.text = nil

        categoryStackView.arrangedSubviews.forEach { subview in
            categoryStackView.removeArrangedSubview(subview)
            subview.removeFromSuperview()
        }
    }

    func configure(with product: Product) {
        productNameLabel.text = product.name
        priceLabel.text = formatPrice(product.price)
        stockLabel.text = "Stock: \(product.stock)"
        brandLabel.text = product.brand

        for category in product.categories {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 12)
            label.textColor = UIColor.darkGray
            label.text = category
            categoryStackView.addArrangedSubview(label)
        }
    }

    private func formatPrice(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "$%.2f", value)
    }
}