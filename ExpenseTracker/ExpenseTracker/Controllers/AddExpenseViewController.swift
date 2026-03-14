import UIKit

class AddExpenseViewController: UIViewController {

    // MARK: - Edit mode support
    var expenseToEdit: Expense?

    // MARK: - Subviews

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.keyboardDismissMode = .onDrag
        return sv
    }()

    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let amountCard = CardView()
    private let amountTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "0.00"
        tf.keyboardType = .decimalPad
        tf.font = .systemFont(ofSize: 40, weight: .bold)
        tf.textAlignment = .center
        tf.textColor = .label
        return tf
    }()

    private let amountCurrencyLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.text = NumberFormatter.currency.currencySymbol ?? "$"
        l.font = .systemFont(ofSize: 28, weight: .medium)
        l.textColor = .secondaryLabel
        return l
    }()

    private let categoryCard = CardView()
    private let categoryLabel = SectionHeaderLabel(text: "Category")
    private let categoryCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 12
        layout.itemSize = CGSize(width: 90, height: 80)
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        return cv
    }()

    private let detailsCard = CardView()
    private let detailsLabel = SectionHeaderLabel(text: "Details")

    private let dateLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.text = "Date"
        l.font = .systemFont(ofSize: 15)
        l.textColor = .secondaryLabel
        return l
    }()

    private let datePicker: UIDatePicker = {
        let dp = UIDatePicker()
        dp.translatesAutoresizingMaskIntoConstraints = false
        dp.datePickerMode = .date
        dp.preferredDatePickerStyle = .compact
        dp.maximumDate = Date()
        return dp
    }()

    private let separatorLine1: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = .separator
        return v
    }()

    private let notesLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.text = "Notes"
        l.font = .systemFont(ofSize: 15)
        l.textColor = .secondaryLabel
        return l
    }()

    private let notesTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Optional note..."
        tf.font = .systemFont(ofSize: 15)
        tf.returnKeyType = .done
        return tf
    }()

    private let saveButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Save Expense"
        config.cornerStyle = .large
        config.baseBackgroundColor = .systemIndigo
        config.buttonSize = .large
        let b = UIButton(configuration: config)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let budgetCard = CardView()
    private let budgetHeaderLabel = SectionHeaderLabel(text: "Monthly Budget")
    private let budgetTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Set monthly budget..."
        tf.keyboardType = .decimalPad
        tf.font = .systemFont(ofSize: 15)
        tf.clearButtonMode = .whileEditing
        return tf
    }()

    // MARK: - State

    private var selectedCategory: ExpenseCategory = .food
    private let categories = ExpenseCategory.allCases

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = expenseToEdit != nil ? "Edit Expense" : "Add Expense"
        view.backgroundColor = .systemGroupedBackground
        setupScrollView()
        setupAmountSection()
        setupCategorySection()
        setupDetailsSection()
        setupBudgetSection()
        setupSaveButton()
        setupKeyboardHandling()
        configureForEdit()

        categoryCollectionView.dataSource = self
        categoryCollectionView.delegate = self
        categoryCollectionView.register(CategoryCollectionViewCell.self,
                                         forCellWithReuseIdentifier: CategoryCollectionViewCell.reuseIdentifier)
        notesTextField.delegate = self
    }

    // MARK: - Layout

    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }

    private func setupAmountSection() {
        amountCard.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(amountCard)

        let row = UIStackView(arrangedSubviews: [amountCurrencyLabel, amountTextField])
        row.translatesAutoresizingMaskIntoConstraints = false
        row.axis = .horizontal
        row.spacing = 4
        row.alignment = .center
        amountCard.addSubview(row)

        NSLayoutConstraint.activate([
            amountCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            amountCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            amountCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            row.centerXAnchor.constraint(equalTo: amountCard.centerXAnchor),
            row.topAnchor.constraint(equalTo: amountCard.topAnchor, constant: 24),
            row.bottomAnchor.constraint(equalTo: amountCard.bottomAnchor, constant: -24)
        ])
    }

    private func setupCategorySection() {
        categoryCard.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(categoryCard)
        categoryCard.addSubview(categoryLabel)
        categoryCard.addSubview(categoryCollectionView)

        NSLayoutConstraint.activate([
            categoryCard.topAnchor.constraint(equalTo: amountCard.bottomAnchor, constant: 12),
            categoryCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            categoryLabel.topAnchor.constraint(equalTo: categoryCard.topAnchor, constant: 16),
            categoryLabel.leadingAnchor.constraint(equalTo: categoryCard.leadingAnchor, constant: 16),

            categoryCollectionView.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 12),
            categoryCollectionView.leadingAnchor.constraint(equalTo: categoryCard.leadingAnchor),
            categoryCollectionView.trailingAnchor.constraint(equalTo: categoryCard.trailingAnchor),
            categoryCollectionView.heightAnchor.constraint(equalToConstant: 80),
            categoryCollectionView.bottomAnchor.constraint(equalTo: categoryCard.bottomAnchor, constant: -16)
        ])
    }

    private func setupDetailsSection() {
        detailsCard.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(detailsCard)
        detailsCard.addSubview(detailsLabel)
        detailsCard.addSubview(dateLabel)
        detailsCard.addSubview(datePicker)
        detailsCard.addSubview(separatorLine1)
        detailsCard.addSubview(notesLabel)
        detailsCard.addSubview(notesTextField)

        NSLayoutConstraint.activate([
            detailsCard.topAnchor.constraint(equalTo: categoryCard.bottomAnchor, constant: 12),
            detailsCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            detailsCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            detailsLabel.topAnchor.constraint(equalTo: detailsCard.topAnchor, constant: 16),
            detailsLabel.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 16),

            dateLabel.topAnchor.constraint(equalTo: detailsLabel.bottomAnchor, constant: 16),
            dateLabel.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 16),
            dateLabel.centerYAnchor.constraint(equalTo: datePicker.centerYAnchor),

            datePicker.trailingAnchor.constraint(equalTo: detailsCard.trailingAnchor, constant: -16),
            datePicker.topAnchor.constraint(equalTo: detailsLabel.bottomAnchor, constant: 12),

            separatorLine1.topAnchor.constraint(equalTo: datePicker.bottomAnchor, constant: 12),
            separatorLine1.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 16),
            separatorLine1.trailingAnchor.constraint(equalTo: detailsCard.trailingAnchor, constant: -16),
            separatorLine1.heightAnchor.constraint(equalToConstant: 0.5),

            notesLabel.topAnchor.constraint(equalTo: separatorLine1.bottomAnchor, constant: 14),
            notesLabel.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 16),

            notesTextField.topAnchor.constraint(equalTo: separatorLine1.bottomAnchor, constant: 12),
            notesTextField.leadingAnchor.constraint(equalTo: notesLabel.trailingAnchor, constant: 12),
            notesTextField.trailingAnchor.constraint(equalTo: detailsCard.trailingAnchor, constant: -16),
            notesTextField.centerYAnchor.constraint(equalTo: notesLabel.centerYAnchor),
            notesTextField.bottomAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: -16)
        ])
    }

    private func setupBudgetSection() {
        budgetCard.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(budgetCard)
        budgetCard.addSubview(budgetHeaderLabel)
        budgetCard.addSubview(budgetTextField)

        let currentBudget = BudgetManager.monthlyBudget
        if currentBudget > 0 {
            budgetTextField.text = String(format: "%.2f", currentBudget)
        }

        budgetTextField.addTarget(self, action: #selector(budgetChanged), for: .editingChanged)

        NSLayoutConstraint.activate([
            budgetCard.topAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: 12),
            budgetCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            budgetCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            budgetHeaderLabel.topAnchor.constraint(equalTo: budgetCard.topAnchor, constant: 16),
            budgetHeaderLabel.leadingAnchor.constraint(equalTo: budgetCard.leadingAnchor, constant: 16),

            budgetTextField.topAnchor.constraint(equalTo: budgetHeaderLabel.bottomAnchor, constant: 12),
            budgetTextField.leadingAnchor.constraint(equalTo: budgetCard.leadingAnchor, constant: 16),
            budgetTextField.trailingAnchor.constraint(equalTo: budgetCard.trailingAnchor, constant: -16),
            budgetTextField.bottomAnchor.constraint(equalTo: budgetCard.bottomAnchor, constant: -16)
        ])
    }

    private func setupSaveButton() {
        contentView.addSubview(saveButton)
        saveButton.addTarget(self, action: #selector(saveExpense), for: .touchUpInside)

        NSLayoutConstraint.activate([
            saveButton.topAnchor.constraint(equalTo: budgetCard.bottomAnchor, constant: 24),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 52),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    private func configureForEdit() {
        guard let expense = expenseToEdit else { return }
        amountTextField.text = String(format: "%.2f", expense.amount)
        datePicker.date = expense.date ?? Date()
        notesTextField.text = expense.notes

        let cat = ExpenseCategory.from(expense.category ?? "Other")
        selectedCategory = cat
        if let index = categories.firstIndex(of: cat) {
            let indexPath = IndexPath(item: index, section: 0)
            categoryCollectionView.selectItem(at: indexPath, animated: false, scrollPosition: .centeredHorizontally)
        }

        var config = saveButton.configuration
        config?.title = "Update Expense"
        saveButton.configuration = config
    }

    // MARK: - Actions

    @objc private func saveExpense() {
        guard let amountText = amountTextField.text,
              let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else {
            showAlert(title: "Invalid Amount", message: "Please enter a valid amount greater than 0.")
            return
        }

        let notes = notesTextField.text ?? ""
        let date = datePicker.date

        if let expense = expenseToEdit {
            CoreDataStack.shared.updateExpense(expense,
                                               amount: amount,
                                               category: selectedCategory.rawValue,
                                               date: date,
                                               notes: notes)
        } else {
            _ = CoreDataStack.shared.createExpense(amount: amount,
                                                   category: selectedCategory.rawValue,
                                                   date: date,
                                                   notes: notes)
        }

        checkBudget(totalAdded: amount)

        if expenseToEdit != nil {
            navigationController?.popViewController(animated: true)
        } else {
            clearForm()
            showSuccessFeedback()
            NotificationCenter.default.post(name: .expenseDataChanged, object: nil)
        }
        NotificationCenter.default.post(name: .expenseDataChanged, object: nil)
    }

    private func checkBudget(totalAdded: Double) {
        guard BudgetManager.hasBudget else { return }
        let calendar = Calendar.current
        let now = Date()
        let expenses = CoreDataStack.shared.fetchExpensesForMonth(year: calendar.component(.year, from: now),
                                                                   month: calendar.component(.month, from: now))
        let total = expenses.reduce(0) { $0 + $1.amount }
        if BudgetManager.isBudgetExceeded(totalSpend: total) {
            let budget = NumberFormatter.currency.string(from: NSNumber(value: BudgetManager.monthlyBudget)) ?? ""
            let spent = NumberFormatter.currency.string(from: NSNumber(value: total)) ?? ""
            showAlert(title: "Budget Exceeded!",
                      message: "You've spent \(spent) this month, exceeding your \(budget) budget.")
        }
    }

    @objc private func budgetChanged() {
        if let text = budgetTextField.text, let value = Double(text) {
            BudgetManager.monthlyBudget = value
        } else if budgetTextField.text?.isEmpty == true {
            BudgetManager.monthlyBudget = 0
        }
    }

    private func clearForm() {
        amountTextField.text = ""
        notesTextField.text = ""
        datePicker.date = Date()
        selectedCategory = .food
        categoryCollectionView.selectItem(at: IndexPath(item: 0, section: 0),
                                          animated: true, scrollPosition: .left)
    }

    private func showSuccessFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        let banner = BannerView(message: "Expense saved!")
        view.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            banner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            banner.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, constant: -32)
        ])
        UIView.animate(withDuration: 0.3, animations: { banner.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, animations: { banner.alpha = 0 }) { _ in
                banner.removeFromSuperview()
            }
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        scrollView.contentInset.bottom = keyboardFrame.height
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
    }
}

// MARK: - UICollectionViewDataSource

extension AddExpenseViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        categories.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: CategoryCollectionViewCell.reuseIdentifier, for: indexPath
        ) as! CategoryCollectionViewCell
        let cat = categories[indexPath.item]
        cell.configure(with: cat, isSelected: cat == selectedCategory)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedCategory = categories[indexPath.item]
        collectionView.reloadData()
    }
}

// MARK: - UITextFieldDelegate

extension AddExpenseViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - Notification

extension Notification.Name {
    static let expenseDataChanged = Notification.Name("expenseDataChanged")
}

// MARK: - Reusable UI Components

final class CardView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 14
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.05
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 6
    }
    required init?(coder: NSCoder) { fatalError() }
}

final class SectionHeaderLabel: UILabel {
    init(text: String) {
        super.init(frame: .zero)
        self.text = text
        font = .systemFont(ofSize: 13, weight: .semibold)
        textColor = .secondaryLabel
        translatesAutoresizingMaskIntoConstraints = false
    }
    required init?(coder: NSCoder) { fatalError() }
}

final class BannerView: UIView {
    init(message: String) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        alpha = 0
        backgroundColor = .systemGreen
        layer.cornerRadius = 12
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = message
        label.textColor = .white
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - CategoryCollectionViewCell

final class CategoryCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "CategoryCollectionViewCell"

    private let iconContainer: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 18
        return v
    }()
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFit
        iv.tintColor = .white
        return iv
    }()
    private let nameLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 11, weight: .medium)
        l.textAlignment = .center
        l.numberOfLines = 1
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        iconContainer.addSubview(iconImageView)
        contentView.addSubview(iconContainer)
        contentView.addSubview(nameLabel)
        NSLayoutConstraint.activate([
            iconContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            iconContainer.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 44),
            iconContainer.heightAnchor.constraint(equalToConstant: 44),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 22),
            iconImageView.heightAnchor.constraint(equalToConstant: 22),

            nameLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(with category: ExpenseCategory, isSelected: Bool) {
        iconContainer.backgroundColor = isSelected ? category.color : category.color.withAlphaComponent(0.25)
        iconImageView.tintColor = isSelected ? .white : category.color
        iconImageView.image = UIImage(systemName: category.icon)
        nameLabel.text = category.rawValue
        nameLabel.textColor = isSelected ? category.color : .secondaryLabel
        contentView.transform = isSelected ? CGAffineTransform(scaleX: 1.05, y: 1.05) : .identity
    }
}
