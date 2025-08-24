import Foundation
import UIKit

public enum ExportFormat: String {
    case csv = "CSV"
    case xlsx = "XLSX"
    case pdf = "PDF"
}

public struct InvoiceDto {
    public let id: String
    public let date: Date
    public let customerName: String
    public let amount: Double
    public let status: String

    public init(id: String, date: Date, customerName: String, amount: Double, status: String) {
        self.id = id
        self.date = date
        self.customerName = customerName
        self.amount = amount
        self.status = status
    }
}

public final class ExportService {

    public static let shared = ExportService()
    private init() {}

    public func exportInvoices(_ invoices: [InvoiceDto], format: ExportFormat, presentingFrom viewController: UIViewController) {
        DispatchQueue.main.async {
            var result: (URL, Bool)?
            switch format {
            case .csv:
                result = self.createCSV(from: invoices)
            case .xlsx:
                result = self.createXLSXLike(from: invoices)
            case .pdf:
                result = self.createPDF(from: invoices)
            }

            guard let res = result else {
                self.presentError(messageKey: "Export_Message_FileCreationFailed", on: viewController)
                return
            }

            if format == .xlsx && res.1 {
                self.presentXLSXFallbackWarning(on: viewController)
            }

            self.presentActivityController(with: res.0, from: viewController)
        }
    }

    // MARK: - Private helpers

    private func createCSV(from invoices: [InvoiceDto]) -> (URL, Bool)? {
        var lines: [String] = []
        let header = ["Invoice ID", "Date", "Customer", "Amount", "Status"]
        lines.append(header.map { "\"\(escapeCSV($0))\"" }.joined(separator: ","))

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .currency
        currencyFormatter.locale = Locale.current

        for inv in invoices {
            let dateStr = dateFormatter.string(from: inv.date)
            let amountStr = currencyFormatter.string(from: NSNumber(value: inv.amount)) ?? String(format: "%.2f", inv.amount)
            let row = [
                inv.id,
                dateStr,
                inv.customerName,
                amountStr,
                inv.status
            ]
            let csvRow = row.map { "\"\(escapeCSV($0))\"" }.joined(separator: ",")
            lines.append(csvRow)
        }

        let content = lines.joined(separator: "\n")
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(csvFileName())

        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return (fileURL, false)
        } catch {
            return nil
        }
    }

    private func createXLSXLike(from invoices: [InvoiceDto]) -> (URL, Bool)? {
        // Fallback to CSV for XLSX request
        return createCSV(from: invoices)
    }

    private func createPDF(from invoices: [InvoiceDto]) -> (URL, Bool)? {
        let tempDir = FileManager.default.temporaryDirectory
        let pdfURL = tempDir.appendingPathComponent(pdfFileName())

        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .currency
        currencyFormatter.locale = Locale.current

        do {
            try renderer.writePDF(to: pdfURL) { context in
                context.beginPage()
                var yCursor: CGFloat = 40

                // Title
                let title = "Invoices Export"
                let titleAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 20)
                ]
                let titleRect = CGRect(x: 20, y: yCursor, width: pageRect.width - 40, height: 28)
                (title as NSString).draw(in: titleRect, withAttributes: titleAttributes)
                yCursor += 36

                // Summary
                let totalInvoices = invoices.count
                let totalAmount = invoices.reduce(0.0) { $0 + $1.amount }
                let summaryText = "Total Invoices: \(totalInvoices)    Total Amount: \(currencyFormatter.string(from: NSNumber(value: totalAmount)) ?? "")"
                let summaryAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12)
                ]
                let summaryRect = CGRect(x: 20, y: yCursor, width: pageRect.width - 40, height: 20)
                (summaryText as NSString).draw(in: summaryRect, withAttributes: summaryAttributes)
                yCursor += 28

                // Header
                let headers = ["Invoice ID", "Date", "Customer", "Amount", "Status"]
                let headerFont = UIFont.boldSystemFont(ofSize: 12)
                var x: CGFloat = 20
                let cellW: CGFloat = (pageRect.width - 40) / CGFloat(headers.count)
                for h in headers {
                    let hRect = CGRect(x: x, y: yCursor, width: cellW, height: 16)
                    (h as NSString).draw(in: hRect, withAttributes: [.font: headerFont])
                    x += cellW
                }
                yCursor += 18

                // Rows
                let bodyFont = UIFont.systemFont(ofSize: 12)
                for inv in invoices {
                    var xCursor: CGFloat = 20
                    let dateStr = dateFormatter.string(from: inv.date)
                    let amountStr = currencyFormatter.string(from: NSNumber(value: inv.amount)) ?? String(format: "%.2f", inv.amount)
                    let row = [inv.id, dateStr, inv.customerName, amountStr, inv.status]
                    for (idx, value) in row.enumerated() {
                        let rect = CGRect(x: xCursor, y: yCursor, width: cellW, height: 16)
                        (value as NSString).draw(in: rect, withAttributes: [.font: bodyFont])
                        xCursor += cellW
                        if idx == row.count - 1 {
                            // end line
                        }
                    }
                    yCursor += 18

                    // Simple page break if needed
                    if yCursor > pageRect.height - 40 {
                        context.beginPage()
                        yCursor = 40
                    }
                }
            }
            return (pdfURL, false)
        } catch {
            return nil
        }
    }

    private func presentActivityController(with fileURL: URL, from viewController: UIViewController) {
        let activityVC = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)

        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = viewController.view
            popover.sourceRect = CGRect(x: viewController.view.bounds.midX, y: viewController.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }

        activityVC.completionWithItemsHandler = { (_, _, _, _ ) in
            // Cleanup temp file after export activity
            try? FileManager.default.removeItem(at: fileURL)
        }

        viewController.present(activityVC, animated: true, completion: nil)
    }

    private func presentError(messageKey: String, on viewController: UIViewController, _ args: CVarArg...) {
        let message = localized(messageKey, args...)
        let title = localized("Export_Error_Title")
        let ok = localized("OK")
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: ok, style: .default, handler: nil))
        viewController.present(alert, animated: true, completion: nil)
    }

    private func presentXLSXFallbackWarning(on viewController: UIViewController) {
        let title = localized("Export_XLSXFallback_Title")
        let message = localized("Export_XLSXFallback_Message")
        let ok = localized("OK")
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: ok, style: .default, handler: nil))
        viewController.present(alert, animated: true, completion: nil)
    }

    private func localized(_ key: String, _ args: CVarArg...) -> String {
        let format = NSLocalizedString(key, comment: "")
        return String(format: format, locale: Locale.current, arguments: args)
    }

    private func escapeCSV(_ field: String) -> String {
        var field = field
        field = field.replacingOccurrences(of: "\"", with: "\"\"")
        return field
    }

    private func csvFileName() -> String {
        "InvoicesExport_\(timestampString()).csv"
    }

    private func pdfFileName() -> String {
        "InvoicesExport_\(timestampString()).pdf"
    }

    private func timestampString() -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyyMMdd_HHmmss"
        return df.string(from: Date())
    }
}