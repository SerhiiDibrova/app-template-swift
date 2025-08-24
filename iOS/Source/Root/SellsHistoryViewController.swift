import UIKit

class SellsHistoryViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var lblTotalItemResult: UILabel!
    @IBOutlet weak var txtSearchSellHistory: UITextField!
    @IBOutlet weak var btnCancelSearch: UIButton!
    @IBOutlet weak var btnRefresh: UIButton!

    private var viewModel: SellsHistoryViewModel = SellsHistoryViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self
        let nib = UINib(nibName: "OrderHistoryCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "OrderHistoryCell")

        viewModel.onUpdate = { [weak self] in
            DispatchQueue.main.async {
                self?.tableView.reloadData()
                self?.updateTotalLabel()
                if let selectedIndexPaths = self?.tableView.indexPathsForSelectedRows {
                    for indexPath in selectedIndexPaths {
                        self?.tableView.deselectRow(at: indexPath, animated: false)
                    }
                }
            }
        }

        viewModel.load(searchKey: nil)
    }

    private func populateGridView(searchKey: String?) {
        viewModel.load(searchKey: searchKey)
        // UI refresh will be handled by onUpdate
    }

    private func refreshContent() {
        populateGridView(searchKey: nil)
        txtSearchSellHistory.text = ""
    }

    private func updateTotalLabel() {
        let count = viewModel.orders.count
        let format = NSLocalizedString("TotalItemsFormat", value: "Total: %d", comment: "Total items format")
        lblTotalItemResult.text = String(format: format, count)
    }

    @IBAction func cancelSearchTapped(_ sender: UIButton) {
        refreshContent()
    }

    @IBAction func refreshTapped(_ sender: UIButton) {
        refreshContent()
    }

    @IBAction func searchTextChanged(_ sender: UITextField) {
        populateGridView(searchKey: sender.text)
    }
}

extension SellsHistoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.orders.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "OrderHistoryCell", for: indexPath) as? OrderHistoryCell else {
            return UITableViewCell()
        }
        let order = viewModel.orders[indexPath.row]
        cell.configure(with: order)
        return cell
    }
}

extension SellsHistoryViewController: UITableViewDelegate {
    // Future delegate methods can be implemented here if needed
}