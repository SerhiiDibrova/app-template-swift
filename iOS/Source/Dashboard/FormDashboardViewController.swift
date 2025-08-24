// package DashboardForm

import UIKit
import Combine

// MARK: - Models

struct KPIModel {
    let id: String
    let title: String
    let value: String?
}

struct TrendPoint {
    let date: Date
    let value: Double
}

struct Activity {
    let id: String
    let title: String
    let date: Date
}

// MARK: - Period

enum DashboardPeriod {
    case daily
    case weekly
    case monthly
}

extension DashboardPeriod {
    var displayTitle: String {
        switch self {
        case .daily:
            return NSLocalizedString("Period_Day", comment: "Daily period")
        case .weekly:
            return NSLocalizedString("Period_Week", comment: "Weekly period")
        case .monthly:
            return NSLocalizedString("Period_Month", comment: "Monthly period")
        }
    }
}

// MARK: - Protocols

protocol PeriodSelectorViewDelegate: AnyObject {
    func periodDidChange(to period: DashboardPeriod)
}

protocol DashboardViewModelProtocol: AnyObject {
    var metricsPublisher: AnyPublisher<[KPIModel], Never> { get }
    var trendPublisher: AnyPublisher<[TrendPoint], Never> { get }
    var activitiesPublisher: AnyPublisher<[Activity], Never> { get }
    var isLoadingPublisher: AnyPublisher<Bool, Never> { get }

    func loadDashboardData(for period: DashboardPeriod)
    func currentPeriod() -> DashboardPeriod
}

// MARK: - UI Components

class PeriodSelectorView: UIView {
    weak var delegate: PeriodSelectorViewDelegate?
    private let segmentedControl = UISegmentedControl()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        let periods: [DashboardPeriod] = [.daily, .weekly, .monthly]
        for (idx, period) in periods.enumerated() {
            let title = period.displayTitle
            segmentedControl.insertSegment(withTitle: title, at: idx, animated: false)
        }
        segmentedControl.selectedSegmentIndex = 1
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        addSubview(segmentedControl)

        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: topAnchor),
            segmentedControl.bottomAnchor.constraint(equalTo: bottomAnchor),
            segmentedControl.leadingAnchor.constraint(equalTo: leadingAnchor),
            segmentedControl.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        accessibilityIdentifier = "periodSelector"
        accessibilityLabel = NSLocalizedString("PeriodSelector", comment: "Period selector control")
        // Do not mark as a single accessibility element to expose segments
        isAccessibilityElement = false
    }

    @objc private func segmentChanged() {
        let periodIndex = segmentedControl.selectedSegmentIndex
        guard periodIndex >= 0 && periodIndex < 3 else { return }
        let period: DashboardPeriod
        switch periodIndex {
        case 0: period = .daily
        case 1: period = .weekly
        default: period = .monthly
        }
        delegate?.periodDidChange(to: period)
    }
}

class KPIBlockView: UIView {
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()

    init() {
        super.init(frame: .zero)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    func configure(with metric: KPIModel) {
        titleLabel.text = metric.title
        valueLabel.text = metric.value ?? "N/A"
        accessibilityLabel = "\(metric.title), \(metric.value ?? "N/A")"
        accessibilityHint = "KPI value"
    }

    func setValue(_ value: String) {
        valueLabel.text = value
    }

    private func setup() {
        addSubview(titleLabel)
        addSubview(valueLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        titleLabel.textColor = .secondaryLabel

        valueLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        valueLabel.textColor = .label

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),

            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            valueLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])

        accessibilityIdentifier = "kpiBlock"
        isAccessibilityElement = true
    }
}

class TrendChartView: UIView {
    private let lastValueLabel = UILabel()

    init() {
        super.init(frame: .zero)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    func configure(with points: [TrendPoint]) {
        if let last = points.last {
            lastValueLabel.text = String(format: "%.2f", last.value)
        } else {
            lastValueLabel.text = "N/A"
        }
    }

    private func setup() {
        addSubview(lastValueLabel)
        lastValueLabel.translatesAutoresizingMaskIntoConstraints = false
        lastValueLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        lastValueLabel.textAlignment = .center
        NSLayoutConstraint.activate([
            lastValueLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            lastValueLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        accessibilityIdentifier = "trendChartView"
        isAccessibilityElement = true
    }
}

class ActivityCell: UITableViewCell {
    static let reuseIdentifier = "ActivityCell"

    private let titleLabel = UILabel()
    private let dateLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    func configure(with activity: Activity) {
        titleLabel.text = activity.title
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        dateLabel.text = formatter.string(from: activity.date)
        accessoryType = .disclosureIndicator
    }

    private func setup() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(dateLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        dateLabel.font = UIFont.systemFont(ofSize: 12, weight: .light)
        dateLabel.textColor = .secondaryLabel

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            dateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            dateLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            dateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }
}

// MARK: - ViewModel

final class DefaultDashboardViewModel: DashboardViewModelProtocol {
    @Published private(set) var metrics: [KPIModel] = []
    @Published private(set) var trendPoints: [TrendPoint] = []
    @Published private(set) var recentActivities: [Activity] = []
    @Published private(set) var isLoading: Bool = false

    var metricsPublisher: AnyPublisher<[KPIModel], Never> { $metrics.eraseToAnyPublisher() }
    var trendPublisher: AnyPublisher<[TrendPoint], Never> { $trendPoints.eraseToAnyPublisher() }
    var activitiesPublisher: AnyPublisher<[Activity], Never> { $recentActivities.eraseToAnyPublisher() }
    var isLoadingPublisher: AnyPublisher<Bool, Never> { $isLoading.eraseToAnyPublisher() }

    private var period: DashboardPeriod = .weekly

    func loadDashboardData(for period: DashboardPeriod) {
        self.period = period
        isLoading = true

        DispatchQueue.global().asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self = self else { return }

            let metrics = [
                KPIModel(id: "revenue", title: NSLocalizedString("KPI_Revenue", comment: "Revenue KPI"), value: "$\(Int.random(in: 1000...9999))k"),
                KPIModel(id: "users", title: NSLocalizedString("KPI_Users", comment: "Users KPI"), value: "\(Int.random(in: 1000...9999))"),
                KPIModel(id: "ctr", title: NSLocalizedString("KPI_CTR", comment: "CTR KPI"), value: "\(Int.random(in: 1...8))%")
            ]

            let count = 7
            var trend: [TrendPoint] = []
            for i in 0..<count {
                let date = Date().addingTimeInterval(TimeInterval(-60 * 60 * 24 * (count - i)))
                let value = Double.random(in: 10.0...100.0)
                trend.append(TrendPoint(date: date, value: value))
            }

            let activities: [Activity] = (0..<Int.random(in: 0...5)).map { idx in
                Activity(id: UUID().uuidString, title: "Activity \(idx + 1)", date: Date().addingTimeInterval(-Double(3600 * idx)))
            }

            DispatchQueue.main.async {
                self.metrics = metrics
                self.trendPoints = trend
                self.recentActivities = activities
                self.isLoading = false
            }
        }
    }

    func currentPeriod() -> DashboardPeriod {
        return period
    }
}

// MARK: - View Controller

class FormDashboardViewController: UIViewController {
    private let viewModel: DashboardViewModelProtocol
    private var cancellables = Set<AnyCancellable>()
    private var hasLoadedInitialData = false

    // UI
    private let periodSelectorView = PeriodSelectorView()
    private let kpiStackView = UIStackView()
    private var kpiBlocks: [String: KPIBlockView] = [:]
    private var kpiOrder: [String] = ["revenue", "users", "ctr"]
    private let trendChartView = TrendChartView()
    private let activitiesTableView = UITableView()
    private var activities: [Activity] = []

    init(viewModel: DashboardViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    convenience init() {
        self.init(viewModel: DefaultDashboardViewModel())
    }

    required init?(coder: NSCoder) {
        self.viewModel = DefaultDashboardViewModel()
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !hasLoadedInitialData {
            viewModel.loadDashboardData(for: viewModel.currentPeriod())
            hasLoadedInitialData = true
        }
    }

    private func setupUI() {
        // Period selector
        periodSelectorView.delegate = self
        view.addSubview(periodSelectorView)
        periodSelectorView.translatesAutoresizingMaskIntoConstraints = false

        // KPI stack
        kpiStackView.axis = .horizontal
        kpiStackView.alignment = .fill
        kpiStackView.distribution = .fillEqually
        kpiStackView.spacing = 8
        view.addSubview(kpiStackView)
        kpiStackView.translatesAutoresizingMaskIntoConstraints = false

        // Initialize KPI blocks and map by id
        for id in kpiOrder {
            let block = KPIBlockView()
            block.accessibilityIdentifier = "kpiBlock_\(id)"
            kpiBlocks[id] = block
            kpiStackView.addArrangedSubview(block)
        }

        // Trend chart
        view.addSubview(trendChartView)
        trendChartView.translatesAutoresizingMaskIntoConstraints = false

        // Activities table
        activitiesTableView.register(ActivityCell.self, forCellReuseIdentifier: ActivityCell.reuseIdentifier)
        activitiesTableView.dataSource = self
        activitiesTableView.delegate = self
        view.addSubview(activitiesTableView)
        activitiesTableView.translatesAutoresizingMaskIntoConstraints = false

        // Refresh
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        activitiesTableView.refreshControl = refreshControl

        // Constraints
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            periodSelectorView.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            periodSelectorView.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            periodSelectorView.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            periodSelectorView.heightAnchor.constraint(equalToConstant: 40),

            kpiStackView.topAnchor.constraint(equalTo: periodSelectorView.bottomAnchor, constant: 12),
            kpiStackView.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            kpiStackView.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            kpiStackView.heightAnchor.constraint(equalToConstant: 80),

            trendChartView.topAnchor.constraint(equalTo: kpiStackView.bottomAnchor, constant: 12),
            trendChartView.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            trendChartView.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            trendChartView.heightAnchor.constraint(equalToConstant: 180),

            activitiesTableView.topAnchor.constraint(equalTo: trendChartView.bottomAnchor, constant: 12),
            activitiesTableView.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            activitiesTableView.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            activitiesTableView.bottomAnchor.constraint(equalTo: safe.bottomAnchor)
        ])
    }

    private func bindViewModel() {
        viewModel.metricsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] metrics in
                self?.updateKPIs(metrics)
            }
            .store(in: &cancellables)

        viewModel.trendPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] points in
                self?.trendChartView.configure(with: points)
            }
            .store(in: &cancellables)

        viewModel.activitiesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] activities in
                self?.activities = activities
                self?.activitiesTableView.reloadData()
            }
            .store(in: &cancellables)

        viewModel.isLoadingPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] loading in
                if loading {
                    self?.activitiesTableView.refreshControl?.beginRefreshing()
                } else {
                    self?.activitiesTableView.refreshControl?.endRefreshing()
                }
            }
            .store(in: &cancellables)
    }

    private func updateKPIs(_ metrics: [KPIModel]) {
        // Bind by id to avoid order fragility
        DispatchQueue.main.async { [weak self] in
            let metricById = Dictionary(uniqueKeysWithValues: metrics.map { ($0.id, $0) })
            for id in self?.kpiOrder ?? [] {
                if let metric = metricById[id], let block = self?.kpiBlocks[id] {
                    block.configure(with: metric)
                } else if let block = self?.kpiBlocks[id] {
                    // No data for this KPI, show N/A and a generic title
                    block.configure(with: KPIModel(id: id, title: id.capitalized, value: nil))
                }
            }
        }
    }

    @objc private func handleRefresh() {
        viewModel.loadDashboardData(for: viewModel.currentPeriod())
    }
}

// MARK: - Table View Data Source / Delegate

extension FormDashboardViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        activities.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(withIdentifier: ActivityCell.reuseIdentifier, for: indexPath) as? ActivityCell else {
            return UITableViewCell()
        }
        let activity = activities[indexPath.row]
        cell.configure(with: activity)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        // No navigation in this mock
    }
}

// MARK: - PeriodSelectorViewDelegate

extension FormDashboardViewController: PeriodSelectorViewDelegate {
    func periodDidChange(to period: DashboardPeriod) {
        viewModel.loadDashboardData(for: period)
    }
}