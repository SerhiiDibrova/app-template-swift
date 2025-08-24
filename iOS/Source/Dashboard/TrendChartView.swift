package TrendChartView

import UIKit

struct TrendPointViewModel {
    let date: Date
    let value: Double
    let currencyCode: String?
}

class TrendChartView: UIView {

    // MARK: - Public API

    func bindPoints(_ newPoints: [TrendPointViewModel]) {
        // Ensure chronological order
        self.points = newPoints.sorted { $0.date < $1.date }
        updateChartPath()
        setNeedsDisplay()
        updateAccessibility()
    }

    func updatePeriodDescription(_ description: String?) {
        self.periodDescription = description
        setNeedsDisplay()
        updateAccessibility()
    }

    // MARK: - Styling & Localization Helpers

    private let axisLabelWidth: CGFloat = 48.0
    private let leftPadding: CGFloat = 40.0
    private let topPadding: CGFloat = 12.0
    private let bottomPadding: CGFloat = 28.0
    private let rightPadding: CGFloat = 12.0

    private var points: [TrendPointViewModel] = []
    private var periodDescription: String?

    // MARK: - Subviews / Layers

    private let titleLabel = UILabel()
    private let legendLabel = UILabel()

    private let chartLayer = CAShapeLayer()
    private let gridLayer = CAShapeLayer()

    // Drawing area
    private var contentRect: CGRect = .zero
    private var leftAxisRect: CGRect = .zero

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSubviews()
    }

    private func setupSubviews() {
        backgroundColor = .clear

        // Title
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = UIColor.label
        titleLabel.textAlignment = .left
        titleLabel.numberOfLines = 1
        titleLabel.text = NSLocalizedString("TrendChart_Title_DailyTotals", comment: "Title for Trend Chart showing daily totals")
        addSubview(titleLabel)

        // Legend
        legendLabel.font = UIFont.systemFont(ofSize: 12)
        legendLabel.textColor = UIColor.secondaryLabel
        legendLabel.textAlignment = .left
        legendLabel.numberOfLines = 1
        legendLabel.text = NSLocalizedString("TrendChart_Legend_DailyTotals", comment: "Legend for Trend Chart") // e.g., "Daily Totals"
        addSubview(legendLabel)

        // Layers
        chartLayer.fillColor = UIColor.clear.cgColor
        chartLayer.lineWidth = 2.0
        chartLayer.lineJoin = .round
        layer.addSublayer(chartLayer)

        gridLayer.fillColor = UIColor.clear.cgColor
        gridLayer.strokeColor = UIColor(white: 0.9, alpha: 1.0).cgColor
        gridLayer.lineWidth = 1.0
        gridLayer.lineDashPattern = [4, 4]
        layer.addSublayer(gridLayer)

        isAccessibilityElement = true
        accessibilityTraits = [.updatesFrequently]

        // Initial accessibility
        updateAccessibility()
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()

        let w = bounds.width
        let h = bounds.height

        // Title and Legend positioning
        let titleHeight: CGFloat = 20.0
        let legendHeight: CGFloat = 18.0
        titleLabel.frame = CGRect(x: 12, y: 8, width: w - 24, height: titleHeight)
        legendLabel.frame = CGRect(x: 12, y: titleLabel.frame.maxY + 6, width: w - 24, height: legendHeight)

        // Chart drawing area
        let chartTop = legendLabel.frame.maxY + 12
        let chartLeft = leftPadding
        let chartRight = w - rightPadding
        let chartBottom = h - bottomPadding

        let axisAreaWidth = axisLabelWidth
        leftAxisRect = CGRect(x: chartLeft - axisAreaWidth, y: chartTop, width: axisAreaWidth, height: chartBottom - chartTop)

        let contentLeft = chartLeft + axisAreaWidth
        let contentWidth = chartRight - contentLeft
        let contentHeight = chartBottom - chartTop

        contentRect = CGRect(x: contentLeft, y: chartTop, width: contentWidth, height: contentHeight)

        gridLayer.frame = contentRect
        chartLayer.frame = contentRect

        // Update grid and chart
        updateGridLayer()
        updateChartPath()

        // Trigger redraw for axis labels
        setNeedsDisplay()
        updateAccessibility()
    }

    // MARK: - Drawing

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }

        // Draw axes labels (Y) in left axis area
        drawYAxisLabels(in: leftAxisRect, context: ctx)

        // Draw X-axis labels (dates)
        drawXAxisLabels(in: contentRect, context: ctx)
    }

    private func drawYAxisLabels(in rect: CGRect, context ctx: CGContext) {
        guard !points.isEmpty else { return }

        let minVal = points.map { $0.value }.min() ?? 0
        let maxVal = points.map { $0.value }.max() ?? 0
        let range = max(0.0001, maxVal - minVal)

        let steps: Int = 4
        let labelAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.label
        ]

        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let value = minVal + Double((1.0 - t)) * range
            let text = formatValue(value)

            let y = rect.minY + t * rect.height
            let textSize = (text as NSString).size(withAttributes: labelAttributes)
            let textX = rect.maxX - 6 - textSize.width
            let textPoint = CGPoint(x: textX, y: y - textSize.height / 2.0)

            // Ensure label stays within bounds
            (text as NSString).draw(at: textPoint, withAttributes: labelAttributes)
        }
    }

    private func drawGridLines(in rect: CGRect, context ctx: CGContext) {
        // Grid is rendered via gridLayer; no drawing here
        // This method kept for compatibility if needed in the future
    }

    private func drawXAxisLabels(in rect: CGRect, context ctx: CGContext) {
        guard points.count > 0 else { return }

        let n = points.count
        let maxLabels = 5
        let step = max(1, n / maxLabels)

        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale.current
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .none

        let labelAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.label
        ]

        for i in 0..<n where i % step == 0 || i == n - 1 {
            let p = points[i]
            let x = rect.minX + (CGFloat(i) / CGFloat(max(1, n - 1))) * rect.width
            let dateText = dateFormatter.string(from: p.date)
            let textSize = (dateText as NSString).size(withAttributes: labelAttributes)

            // Keep labels within view bounds
            let maxYForLabel = bounds.height - 4.0
            let potentialY = rect.maxY + 4.0
            var y = min(potentialY, maxYForLabel - textSize.height)
            if y < 0 { y = 0 }

            var textX = x - textSize.width / 2.0
            // Clamp within rect horizontally
            if textX < rect.minX { textX = rect.minX }
            if textX + textSize.width > rect.maxX { textX = rect.maxX - textSize.width }

            let textPoint = CGPoint(x: textX, y: y)
            (dateText as NSString).draw(at: textPoint, withAttributes: labelAttributes)
        }
    }

    // MARK: - Helpers

    private func updateGridLayer() {
        // Render grid lines into gridLayer
        guard contentRect.width > 0 && contentRect.height > 0 else { return }

        let steps = 4
        let path = UIBezierPath()
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let y = contentRect.minY + t * contentRect.height
            path.move(to: CGPoint(x: contentRect.minX, y: y))
            path.addLine(to: CGPoint(x: contentRect.maxX, y: y))
        }
        gridLayer.path = path.cgPath
        gridLayer.frame = contentRect
    }

    private func updateChartPath() {
        guard points.count > 0 else {
            chartLayer.path = nil
            return
        }

        let sortedPoints = points
        let n = sortedPoints.count
        let minVal = sortedPoints.map { $0.value }.min() ?? 0
        let maxVal = sortedPoints.map { $0.value }.max() ?? 0
        let range = max(0.0001, maxVal - minVal)

        let path = UIBezierPath()
        for (index, p) in sortedPoints.enumerated() {
            let x = contentRect.minX + (CGFloat(index) / CGFloat(max(1, n - 1))) * contentRect.width
            let yRatio = (p.value - minVal) / range
            let y = contentRect.maxY - CGFloat(yRatio) * contentRect.height
            let point = CGPoint(x: x, y: y)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        chartLayer.path = path.cgPath
        chartLayer.frame = contentRect
        let strokeColor = (brandColor() ?? UIColor.systemBlue)
        chartLayer.strokeColor = strokeColor.cgColor
    }

    private func formatValue(_ v: Double) -> String {
        // Determine currency usage robustly
        let codes = points.compactMap { $0.currencyCode?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        var codeToUse: String? = nil
        if !codes.isEmpty {
            var freq: [String: Int] = [:]
            for c in codes {
                freq[c, default: 0] += 1
            }
            if let (best, _) = freq.max(by: { $0.value < $1.value }) {
                codeToUse = best
            }
        }

        if let code = codeToUse {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencyCode = code
            return formatter.string(from: NSNumber(value: v)) ?? String(format: "%.0f", v)
        } else {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: v)) ?? String(format: "%.0f", v)
        }
    }

    private func brandColor() -> UIColor? {
        // Attempt to fetch the brand color from asset catalog; fallback to system color
        if let color = UIColor(named: "BrandColor") {
            return color
        }
        return nil
    }

    // MARK: - Accessibility

    private func updateAccessibility() {
        // Accessible label
        var label = NSLocalizedString("TrendChart_Accessibility_Label", comment: "Trend chart accessibility label")
        if let title = titleLabel.text {
            label = title
        }
        if let period = periodDescription {
            label += ", Period: \(period)"
        }
        accessibilityLabel = label

        // Accessible value
        let total = points.map { $0.value }.reduce(0, +)
        let formatter = NumberFormatter()
        if points.contains(where: { $0.currencyCode != nil }) {
            formatter.numberStyle = .currency
            if let code = points.first(where: { $0.currencyCode != nil })?.currencyCode {
                formatter.currencyCode = code
            }
        } else {
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 0
        }
        let valueStr = formatter.string(from: NSNumber(value: total)) ?? "\(total)"
        accessibilityValue = NSLocalizedString("TrendChart_Accessibility_Total", comment: "Total value for accessibility") + ": \(valueStr)"
    }
}