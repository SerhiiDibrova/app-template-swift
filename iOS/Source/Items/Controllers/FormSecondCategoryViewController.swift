import UIKit

final class FormSecondCategoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private let viewModel: FormSecondCategoryViewModel
    private let tableView = UITableView(frame: .zero, style: .plain)

    public init(viewModel: FormSecondCategoryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        bindViewModel()
        viewModel.load()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.delegate = self

        let cellIdentifier = "ItemCell"
        tableView.register(ItemCell.self, forCellReuseIdentifier: cellIdentifier)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func bindViewModel() {
        viewModel.onItemsUpdated = { [weak self] in
            DispatchQueue.main.async {
                self?.updateUI(with: nil)
            }
        }
    }

    public func updateUI(with items: [SecondCategory]?) {
        tableView.reloadData()
    }

    // UITableViewDataSource

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cellIdentifier = "ItemCell"
        guard let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath) as? ItemCell else {
            return UITableViewCell(style: .default, reuseIdentifier: cellIdentifier)
        }

        let item = viewModel.items[indexPath.row]
        cell.configure(with: item)
        return cell
    }

    // UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        // no-op
    }
}