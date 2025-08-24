import UIKit

public struct InvoiceDto {
    public let id: String
    public let date: Date
    public let customerName: String
    public let amount: Double

    public init(id: String, date: Date, customerName: String, amount: Double) {
        self.id = id
        self.date = date
        self.customerName = customerName
        self.amount = amount
    }
}

public struct InvoiceKPIData {
    public let totalInvoices: Int
    public let totalAmount: Double
    public let averageValue: Double

    public init(totalInvoices: Int, totalAmount: Double, averageValue: Double) {
        self.totalInvoices = totalInvoices
        self.totalAmount = totalAmount
        self.averageValue = averageValue
    }
}

public final class PrintService {

    public static func printInvoices(_ invoices: [InvoiceDto], kpiData: InvoiceKPIData, presentingFrom viewController: UIViewController) {
        guard let pdfURL = Self.createPDF(invoices: invoices, kpiData: kpiData) else {
            let alert = UIAlertController(
                title: NSLocalizedString("Print Error", comment: ""),
                message: NSLocalizedString("Could not generate printable content. Please try again.", comment: ""),
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
            viewController.present(alert, animated: true, completion: nil)
            return
        }

        let printController = UIPrintInteractionController.shared
        if UIPrintInteractionController.canPrint(pdfURL) {
            printController.printingItem = pdfURL
            let printInfo = UIPrintInfo(dictionary: nil)
            printInfo.outputType = .general
            printInfo.jobName = NSLocalizedString("Invoice Report", comment: "")
            printController.printInfo = printInfo
            printController.present(animated: true) { (_, completed, error) in
                if let error = error {
                    let alert = UIAlertController(
                        title: NSLocalizedString("Print Failed", comment: ""),
                        message: error.localizedDescription,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
                    viewController.present(alert, animated: true, completion: nil)
                } else if completed {
                    // Optional: handle success (analytics, etc.)
                }
            }
        } else {
            let alert = UIAlertController(
                title: NSLocalizedString("Cannot Print", comment: ""),
                message: NSLocalizedString("Printing is not available on this device.", comment: ""),
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
            viewController.present(alert, animated: true, completion: nil)
        }
    }

    private static func createPDF(invoices: [InvoiceDto], kpiData: InvoiceKPIData) -> URL? {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 36

        let pdfURL = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("InvoiceReport_\(Int(Date().timeIntervalSince1970)).pdf")

        let format = UIGraphicsPDFRendererFormat()
        let pdfMetaData: [String: Any] = [
            kCGPDFContextTitle as String: NSLocalizedString("Invoice Report", comment: ""),
            kCGPDFContextAuthor as String: NSLocalizedString("InvoiceApp", comment: ""),
            kCGPDFContextSubject as String: NSLocalizedString("Invoice Report", comment: "")
        ]
        format.documentInfo = pdfMetaData

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight), format: format)

        renderer.writePDF(to: pdfURL) { context in
            var y: CGFloat = margin

            func ensureNewPageIfNeeded(_ neededSpace: CGFloat) {
                if y + neededSpace > pageHeight - margin {
                    context.beginPage()
                    y = margin
                }
            }

            let headerFont = UIFont.boldSystemFont(ofSize: 18)
            let headerAttr: [NSAttributedString.Key: Any] = [.font: headerFont]
            let headerText = NSLocalizedString("Invoice Report", comment: "")
            let headerSize = headerText.size(withAttributes: headerAttr)
            let headerX = (pageWidth - headerSize.width) / 2
            headerText.draw(at: CGPoint(x: headerX, y: y), withAttributes: headerAttr)
            y += headerSize.height + 8

            // KPI block
            let kpiFont = UIFont.systemFont(ofSize: 12)
            let kpiLineHeight = kpiFont.lineHeight
            let kpiLines = [
                "\(NSLocalizedString("Total Invoices", comment: "")): \(kpiData.totalInvoices)",
                "\(NSLocalizedString("Total Amount", comment: "")): \(Self.formatCurrency(kpiData.totalAmount))",
                "\(NSLocalizedString("Average Value", comment: "")): \(Self.formatCurrency(kpiData.averageValue))"
            ]
            for line in kpiLines {
                line.draw(at: CGPoint(x: margin, y: y), withAttributes: [.font: kpiFont])
                y += kpiLineHeight + 4
            }
            y += 6

            // Table header
            let tableHeaderFont = UIFont.boldSystemFont(ofSize: 12)
            let tableHeaders = [
                NSLocalizedString("Date", comment: ""),
                NSLocalizedString("Invoice #", comment: ""),
                NSLocalizedString("Customer", comment: ""),
                NSLocalizedString("Amount", comment: "")
            ]
            let colWidths: [CGFloat] = [90, 100, 260, 120]
            var xOffset = margin
            for (idx, t) in tableHeaders.enumerated() {
                t.draw(at: CGPoint(x: xOffset, y: y), withAttributes: [.font: tableHeaderFont])
                xOffset += colWidths[idx]
            }
            y += tableHeaderFont.lineHeight + 6

            // Separator line
            context.cgContext.setLineWidth(0.5)
            context.cgContext.move(to: CGPoint(x: margin, y: y))
            context.cgContext.addLine(to: CGPoint(x: pageWidth - margin, y: y))
            context.cgContext.strokePath()
            y += 6

            // Rows
            let rowFont = UIFont.systemFont(ofSize: 12)
            for inv in invoices {
                ensureNewPageIfNeeded(rowFont.lineHeight + 4)
                xOffset = margin
                let values = [
                    Self.formatDate(inv.date),
                    inv.id,
                    inv.customerName,
                    Self.formatCurrency(inv.amount)
                ]
                for (idx, val) in values.enumerated() {
                    val.draw(at: CGPoint(x: xOffset, y: y), withAttributes: [.font: rowFont])
                    xOffset += colWidths[idx]
                }
                y += rowFont.lineHeight + 4
            }
        }

        return pdfURL
    }

    private static func formatDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .none
        return df.string(from: date)
    }

    private static func formatCurrency(_ value: Double) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.locale = Locale.current
        return nf.string(from: NSNumber(value: value)) ?? String(format: "$%.2f", value)
    }

}