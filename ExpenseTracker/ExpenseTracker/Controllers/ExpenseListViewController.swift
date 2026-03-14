import UIKit

class ExpenseListViewController: UIViewController {

    // MARK: - Subviews

    private let searchController: UISearchController = {
        let sc = UISearchController(searchResultsController: nil)
        sc.obscuresBackgroundDuringPresentation = false
        sc.searchBar.placeholder = "Search expenses..."
        return sc
    }()

    private let filterScrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsHorizontalScrollIndicator = false
        sv.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        return sv
    }()

    private let filterStackView: UIStackView = {
        let sv = UIStackView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .horizontal
        sv.spacing = 8
        sv.alignment = .center
        return sv
    }()

    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.backgroundColor = .systemGroupedBackground
        tv.separatorInset = UIEdgeInsets(top: 0, left: 72, bottom: 0, right: 0)
        tv.rowHeight = UITableView.automaticDimension
        tv.estimatedRowHeight = 72
        return tv
    }()

    private let totalLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        return l
    }()

    private let emptyStateView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.isHidden = true
        return v
    }()

    // MARK: - State

    private var allExpenses: [Expense] = []
    private var filteredExpenses: [Expense] = []
    private var selectedCategory: ExpenseCategory?
    private var filterButtons: [UIButton] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Expenses"
        view.backgroundColor = .systemGroupedBackground

        setupNavigationBar()
        setupFilterBar()
        setupTableView()
        setupEmptyState()
        loadExpenses()

        NotificationCenter.default.addObserver(self,
            selector: #selector(reloadData),
            name: .expenseDataChanged, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadExpenses()
    }

    // MARK: - Setup

    private func setupNavigationBar() {
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        searchController.searchResultsUpdater = self
        definesPresentationContext = true

        let sortButton = UIBarButtonItem(image: UIImage(systemName: "arrow.up.arrow.down"),
                                         style: .plain, target: self, action: #selector(showSortMenu))
        navigationItem.rightBarButtonItem = sortButton
    }

    private func setupFilterBar() {
        view.addSubview(filterScrollView)
        filterScrollView.addSubview(filterStackView)

        NSLayoutConstraint.activate([
            filterScrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            filterScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filterScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            filterScrollView.heightAnchor.constraint(equalToConstant: 50),

            filterStackView.topAnchor.constraint(equalTo: filterScrollView.topAnchor, constant: 8),
            filterStackView.leadingAnchor.constraint(equalTo: filterScrollView.leadingAnchor),
            filterStackView.trailingAnchor.constraint(equalTo: filterScrollView.trailingAnchor),
            filterStackView.bottomAnchor.constraint(equalTo: filterScrollView.bottomAnchor, constant: -8)
        ])

        // "All" button
        let allButton = makePillButton(title: "All", color: .systemIndigo)
        allButton.tag = -1
        allButton.addTarget(self, action: #selector(filterTapped(_:)), for: .touchUpInside)
        allButton.isSelected = true
        filterStackView.addArrangedSubview(allButton)
        filterButtons.append(allButton)

        for (i, cat) in ExpenseCategory.allCases.enumerated() {
            let btn = makePillButton(title: cat.rawValue, color: cat.color)
            btn.tag = i
            btn.addTarget(self, action: #selector(filterTapped(_:)), for: .touchUpInside)
            filterStackView.addArrangedSubview(btn)
            filterButtons.append(btn)
        }
    }

    private func makePillButton(title: String, color: UIColor) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.cornerStyle = .capsule
        config.baseBackgroundColor = color.withAlphaComponent(0.15)
        config.baseForegroundColor = color
        config.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attr in
            var a = attr
            a.font = UIFont.systemFont(ofSize: 13, weight: .medium)
            return a
        }
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }

    private func setupTableView() {
        view.addSubview(tableView)
        view.addSubview(totalLabel)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(ExpenseTableViewCell.self,
                           forCellReuseIdentifier: ExpenseTableViewCell.reuseIdentifier)

        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: filterScrollView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: totalLabel.topAnchor),

            totalLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            totalLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            totalLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            totalLabel.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    private func setupEmptyState() {
        let imageView = UIImageView(image: UIImage(systemName: "tray"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .tertiaryLabel
        imageView.contentMode = .scaleAspectFit

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "No expenses found"
        label.font = .systemFont(ofSize: 17, weight: .medium)
        label.textColor = .tertiaryLabel

        emptyStateView.addSubview(imageView)
        emptyStateView.addSubview(label)
        view.addSubview(emptyStateView)

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 60),
            imageView.heightAnchor.constraint(equalToConstant: 60),
            imageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            imageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),

            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 12),
            label.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            label.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),

            emptyStateView.centerXAnchor.constraint(equalTo: tableView.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: tableView.centerYAnchor)
        ])
    }

    // MARK: - Data

    @objc private func reloadData() {
        loadExpenses()
    }

    private func loadExpenses() {
        allExpenses = CoreDataStack.shared.fetchExpenses()
        applyFilters()
    }

    private func applyFilters() {
        let searchText = searchController.searchBar.text?.lowercased() ?? ""
        filteredExpenses = allExpenses.filter { expense in
            let matchesCategory = selectedCategory == nil ||
                expense.category == selectedCategory?.rawValue
            let matchesSearch = searchText.isEmpty ||
                (expense.category?.lowercased().contains(searchText) == true) ||
                (expense.notes?.lowercased().contains(searchText) == true)
            return matchesCategory && matchesSearch
        }
        updateTotalLabel()
        tableView.reloadData()
        emptyStateView.isHidden = !filteredExpenses.isEmpty
    }

    private func updateTotalLabel() {
        let total = filteredExpenses.reduce(0) { $0 + $1.amount }
        let formatted = NumberFormatter.currency.string(from: NSNumber(value: total)) ?? "0"
        totalLabel.text = "\(filteredExpenses.count) expense\(filteredExpenses.count == 1 ? "" : "s") · Total: \(formatted)"
    }

    // MARK: - Actions

    @objc private func filterTapped(_ sender: UIButton) {
        filterButtons.forEach { btn in
            var config = btn.configuration
            let isNowSelected = btn == sender
            let color: UIColor
            if btn.tag == -1 {
                color = .systemIndigo
            } else {
                color = ExpenseCategory.allCases[btn.tag].color
            }
            config?.baseBackgroundColor = isNowSelected ? color.withAlphaComponent(0.25) : color.withAlphaComponent(0.12)
            btn.configuration = config
        }

        if sender.tag == -1 {
            selectedCategory = nil
        } else {
            selectedCategory = ExpenseCategory.allCases[sender.tag]
        }
        applyFilters()
    }

    @objc private func pullToRefresh() {
        loadExpenses()
        tableView.refreshControl?.endRefreshing()
    }

    @objc private func showSortMenu() {
        let alert = UIAlertController(title: "Sort By", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Date (Newest First)", style: .default) { [weak self] _ in
            self?.allExpenses.sort { ($0.date ?? Date()) > ($1.date ?? Date()) }
            self?.applyFilters()
        })
        alert.addAction(UIAlertAction(title: "Date (Oldest First)", style: .default) { [weak self] _ in
            self?.allExpenses.sort { ($0.date ?? Date()) < ($1.date ?? Date()) }
            self?.applyFilters()
        })
        alert.addAction(UIAlertAction(title: "Amount (High to Low)", style: .default) { [weak self] _ in
            self?.allExpenses.sort { $0.amount > $1.amount }
            self?.applyFilters()
        })
        alert.addAction(UIAlertAction(title: "Amount (Low to High)", style: .default) { [weak self] _ in
            self?.allExpenses.sort { $0.amount < $1.amount }
            self?.applyFilters()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ExpenseListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredExpenses.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ExpenseTableViewCell.reuseIdentifier,
                                                  for: indexPath) as! ExpenseTableViewCell
        cell.configure(with: filteredExpenses[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        let expense = filteredExpenses[indexPath.row]
        CoreDataStack.shared.deleteExpense(expense)
        filteredExpenses.remove(at: indexPath.row)
        if let allIndex = allExpenses.firstIndex(of: expense) {
            allExpenses.remove(at: allIndex)
        }
        tableView.deleteRows(at: [indexPath], with: .automatic)
        updateTotalLabel()
        emptyStateView.isHidden = !filteredExpenses.isEmpty
        NotificationCenter.default.post(name: .expenseDataChanged, object: nil)
    }
}

// MARK: - UITableViewDelegate

extension ExpenseListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let editVC = AddExpenseViewController()
        editVC.expenseToEdit = filteredExpenses[indexPath.row]
        navigationController?.pushViewController(editVC, animated: true)
    }

    func tableView(_ tableView: UITableView, titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath) -> String? {
        "Delete"
    }
}

// MARK: - UISearchResultsUpdating

extension ExpenseListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        applyFilters()
    }
}
