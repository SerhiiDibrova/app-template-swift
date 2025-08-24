import UIKit

final class OrderHistoryCell: UITableViewCell {

    static let reuseIdentifier = "OrderHistoryCell"

    @IBOutlet weak var lblOrderId: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblCustomer: UILabel!
    @IBOutlet weak var lblTotal: UILabel!
    @IBOutlet weak var lblStatus: UILabel!

    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        return df
    }()

    private let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        return nf
    }()

    func configure(with order: OrderHistory) {
        lblOrderId.text = order.orderId
        lblDate.text = dateFormatter.string(from: order.date)
        lblCustomer.text = order.customerName
        let totalValue = order.total
        if let totalString = currencyFormatter.string(from: NSNumber(value: totalValue)) {
            lblTotal.text = totalString
        } else {
            lblTotal.text = "\(totalValue)"
        }
        lblStatus.text = order.status
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        lblOrderId.text = nil
        lblDate.text = nil
        lblCustomer.text = nil
        lblTotal.text = nil
        lblStatus.text = nil
    }
}