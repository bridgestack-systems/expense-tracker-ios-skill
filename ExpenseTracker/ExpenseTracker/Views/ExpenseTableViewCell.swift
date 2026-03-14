import UIKit

class ExpenseTableViewCell: UITableViewCell {

    static let reuseIdentifier = "ExpenseTableViewCell"

    // MARK: - Subviews

    private let iconContainer: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 12
        return v
    }()

    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFit
        iv.tintColor = .white
        return iv
    }()

    private let categoryLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private let notesLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        l.numberOfLines = 1
        return l
    }()

    private let dateLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 12)
        l.textColor = .tertiaryLabel
        return l
    }()

    private let amountLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 16, weight: .bold)
        l.textColor = .label
        l.textAlignment = .right
        return l
    }()

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Setup

    private func setupUI() {
        selectionStyle = .default
        backgroundColor = .clear

        iconContainer.addSubview(iconImageView)
        contentView.addSubview(iconContainer)
        contentView.addSubview(categoryLabel)
        contentView.addSubview(notesLabel)
        contentView.addSubview(dateLabel)
        contentView.addSubview(amountLabel)

        NSLayoutConstraint.activate([
            iconContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 44),
            iconContainer.heightAnchor.constraint(equalToConstant: 44),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 22),
            iconImageView.heightAnchor.constraint(equalToConstant: 22),

            categoryLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            categoryLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            categoryLabel.trailingAnchor.constraint(equalTo: amountLabel.leadingAnchor, constant: -8),

            notesLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 2),
            notesLabel.leadingAnchor.constraint(equalTo: categoryLabel.leadingAnchor),
            notesLabel.trailingAnchor.constraint(equalTo: categoryLabel.trailingAnchor),

            dateLabel.topAnchor.constraint(equalTo: notesLabel.bottomAnchor, constant: 2),
            dateLabel.leadingAnchor.constraint(equalTo: categoryLabel.leadingAnchor),
            dateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),

            amountLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            amountLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            amountLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 80)
        ])
    }

    // MARK: - Configure

    func configure(with expense: Expense) {
        let cat = ExpenseCategory.from(expense.category ?? "Other")
        iconContainer.backgroundColor = cat.color
        iconImageView.image = UIImage(systemName: cat.icon)
        categoryLabel.text = cat.rawValue
        notesLabel.text = expense.notes?.isEmpty == false ? expense.notes : "No notes"
        dateLabel.text = DateFormatter.displayDate.string(from: expense.date ?? Date())
        amountLabel.text = NumberFormatter.currency.string(from: NSNumber(value: expense.amount))
    }
}
