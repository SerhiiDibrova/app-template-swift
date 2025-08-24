import UIKit

public enum PeriodType {
    case today
    case last7Days
    case last30Days
    case custom(startDate: Date, endDate: Date)
}

public protocol PeriodSelectorDelegate: AnyObject {
    func periodSelector(_ selector: PeriodSelectorView, didSelect period: PeriodType)
    func periodSelectorDidRequestCustomRange(_ selector: PeriodSelectorView)
}

public class PeriodSelectorView: UIView {
    public weak var delegate: PeriodSelectorDelegate?

    private let segmentedControl: UISegmentedControl
    private let customButton: UIButton
    private var currentPeriod: PeriodType = .last7Days
    private var customRange: (start: Date, end: Date)?

    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .none
        df.locale = Locale.current
        return df
    }()

    public init(frame: CGRect = .zero) {
        let todayTitle = NSLocalizedString("Today", comment: "Period option")
        let last7DaysTitle = NSLocalizedString("Last 7 Days", comment: "Period option")
        let last30DaysTitle = NSLocalizedString("Last 30 Days", comment: "Period option")

        self.segmentedControl = UISegmentedControl(items: [
            todayTitle,
            last7DaysTitle,
            last30DaysTitle
        ])
        self.customButton = UIButton(type: .system)

        super.init(frame: frame)

        setupView()
        segmentedControl.selectedSegmentIndex = 1
        currentPeriod = .last7Days
        updateAccessibilityForCurrentState()
    }

    required init?(coder: NSCoder) {
        let todayTitle = NSLocalizedString("Today", comment: "Period option")
        let last7DaysTitle = NSLocalizedString("Last 7 Days", comment: "Period option")
        let last30DaysTitle = NSLocalizedString("Last 30 Days", comment: "Period option")

        self.segmentedControl = UISegmentedControl(items: [
            todayTitle,
            last7DaysTitle,
            last30DaysTitle
        ])
        self.customButton = UIButton(type: .system)

        super.init(coder: coder)

        setupView()
        segmentedControl.selectedSegmentIndex = 1
        currentPeriod = .last7Days
        updateAccessibilityForCurrentState()
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false

        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.addTarget(self, action: #selector(segmentChanged(_:)), for: .valueChanged)
        segmentedControl.accessibilityLabel = NSLocalizedString("Period selector", comment: "Accessibility label for period selector")
        addSubview(segmentedControl)

        customButton.setTitle(NSLocalizedString("Custom", comment: "Custom date range option"), for: .normal)
        customButton.translatesAutoresizingMaskIntoConstraints = false
        customButton.addTarget(self, action: #selector(customButtonTapped), for: .touchUpInside)
        customButton.accessibilityLabel = NSLocalizedString("Custom date range", comment: "Accessibility label for custom range button")
        customButton.accessibilityHint = NSLocalizedString("Opens date picker to select a custom date range", comment: "Accessibility hint for custom range button")
        addSubview(customButton)

        NSLayoutConstraint.activate([
            segmentedControl.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            segmentedControl.centerYAnchor.constraint(equalTo: centerYAnchor),
            segmentedControl.heightAnchor.constraint(equalToConstant: 32),

            customButton.leadingAnchor.constraint(equalTo: segmentedControl.trailingAnchor, constant: 8),
            customButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            customButton.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        segmentedControl.setContentHuggingPriority(.defaultLow, for: .horizontal)
        customButton.setContentHuggingPriority(.required, for: .horizontal)
    }

    @objc private func segmentChanged(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0:
            currentPeriod = .today
            customRange = nil
            delegate?.periodSelector(self, didSelect: .today)
        case 1:
            currentPeriod = .last7Days
            customRange = nil
            delegate?.periodSelector(self, didSelect: .last7Days)
        case 2:
            currentPeriod = .last30Days
            customRange = nil
            delegate?.periodSelector(self, didSelect: .last30Days)
        default:
            break
        }
        updateAccessibilityForCurrentState()
    }

    @objc private func customButtonTapped() {
        delegate?.periodSelectorDidRequestCustomRange(self)
    }

    public func setCustomRange(startDate: Date, endDate: Date) {
        self.customRange = (startDate, endDate)
        self.currentPeriod = .custom(startDate: startDate, endDate: endDate)

        let startString = dateFormatter.string(from: startDate)
        let endString = dateFormatter.string(from: endDate)
        let customLabel = NSLocalizedString("Custom", comment: "Custom date range option")
        let title = "\(customLabel) (\(startString) - \(endString))"
        customButton.setTitle(title, for: .normal)

        customButton.accessibilityLabel = NSLocalizedString("Custom date range", comment: "Accessibility label for custom range button")
        customButton.accessibilityValue = "\(startString) to \(endString)"
        updateAccessibilityForCurrentState()
    }

    public func getCurrentPeriod() -> PeriodType {
        return currentPeriod
    }

    public func setInitialPeriod(_ period: PeriodType) {
        switch period {
        case .today:
            segmentedControl.selectedSegmentIndex = 0
            currentPeriod = .today
            customRange = nil
        case .last7Days:
            segmentedControl.selectedSegmentIndex = 1
            currentPeriod = .last7Days
            customRange = nil
        case .last30Days:
            segmentedControl.selectedSegmentIndex = 2
            currentPeriod = .last30Days
            customRange = nil
        case .custom(let start, let end):
            currentPeriod = .custom(startDate: start, endDate: end)
            customRange = (start, end)
            let startString = dateFormatter.string(from: start)
            let endString = dateFormatter.string(from: end)
            let title = "\(NSLocalizedString("Custom", comment: "Custom date range option")) (\(startString) - \(endString))"
            customButton.setTitle(title, for: .normal)
        }
        updateAccessibilityForCurrentState()
    }

    private func updateAccessibilityForCurrentState() {
        switch currentPeriod {
        case .today:
            segmentedControl.accessibilityValue = NSLocalizedString("Today", comment: "Period selected: Today")
        case .last7Days:
            segmentedControl.accessibilityValue = NSLocalizedString("Last 7 days", comment: "Period selected: Last 7 Days")
        case .last30Days:
            segmentedControl.accessibilityValue = NSLocalizedString("Last 30 days", comment: "Period selected: Last 30 Days")
        case .custom(let start, let end):
            let startString = dateFormatter.string(from: start)
            let endString = dateFormatter.string(from: end)
            let fromLabel = NSLocalizedString("Custom range from", comment: "Accessibility for custom range with start date")
            let toLabel = NSLocalizedString("to", comment: "Accessibility for custom range with end date")
            customButton.accessibilityValue = "\(fromLabel) \(startString) \(toLabel) \(endString)"
        }
    }
}