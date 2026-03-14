import UIKit

class AnalyticsViewController: UIViewController {

    // MARK: - Subviews

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let monthNavigationView = MonthNavigationView()

    private let summaryCard = AnalyticsCardView()
    private let totalAmountLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 36, weight: .bold)
        l.textColor = .label
        l.textAlignment = .center
        return l
    }()
    private let totalSubtitleLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        return l
    }()

    private let budgetProgressView = BudgetProgressView()

    private let pieChartCard = AnalyticsCardView()
    private let pieChartView = PieChartView()
    private let legendStackView: UIStackView = {
        let sv = UIStackView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .vertical
        sv.spacing = 8
        sv.distribution = .fill
        return sv
    }()

    private let categoryBreakdownCard = AnalyticsCardView()
    private let breakdownStackView: UIStackView = {
        let sv = UIStackView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .vertical
        sv.spacing = 0
        return sv
    }()

    // MARK: - State

    private var displayYear: Int
    private var displayMonth: Int
    private var expenses: [Expense] = []

    // MARK: - Init

    init() {
        let calendar = Calendar.current
        let now = Date()
        displayYear = calendar.component(.year, from: now)
        displayMonth = calendar.component(.month, from: now)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Analytics"
        view.backgroundColor = .systemGroupedBackground
        setupLayout()
        loadData()

        NotificationCenter.default.addObserver(self,
            selector: #selector(reloadData),
            name: .expenseDataChanged, object: nil)

        monthNavigationView.onPrevious = { [weak self] in self?.navigateMonth(-1) }
        monthNavigationView.onNext = { [weak self] in self?.navigateMonth(1) }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }

    // MARK: - Layout

    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        monthNavigationView.translatesAutoresizingMaskIntoConstraints = false
        summaryCard.translatesAutoresizingMaskIntoConstraints = false
        pieChartCard.translatesAutoresizingMaskIntoConstraints = false
        categoryBreakdownCard.translatesAutoresizingMaskIntoConstraints = false
        budgetProgressView.translatesAutoresizingMaskIntoConstraints = false
        pieChartView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(monthNavigationView)
        contentView.addSubview(summaryCard)
        contentView.addSubview(budgetProgressView)
        contentView.addSubview(pieChartCard)
        contentView.addSubview(categoryBreakdownCard)

        summaryCard.addSubview(totalAmountLabel)
        summaryCard.addSubview(totalSubtitleLabel)

        pieChartCard.addSubview(pieChartView)
        pieChartCard.addSubview(legendStackView)

        let breakdownHeaderLabel = SectionHeaderLabel(text: "BY CATEGORY")
        categoryBreakdownCard.addSubview(breakdownHeaderLabel)
        categoryBreakdownCard.addSubview(breakdownStackView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            monthNavigationView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            monthNavigationView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            monthNavigationView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            monthNavigationView.heightAnchor.constraint(equalToConstant: 44),

            summaryCard.topAnchor.constraint(equalTo: monthNavigationView.bottomAnchor, constant: 12),
            summaryCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            summaryCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            totalAmountLabel.topAnchor.constraint(equalTo: summaryCard.topAnchor, constant: 20),
            totalAmountLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            totalAmountLabel.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -16),

            totalSubtitleLabel.topAnchor.constraint(equalTo: totalAmountLabel.bottomAnchor, constant: 4),
            totalSubtitleLabel.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 16),
            totalSubtitleLabel.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -16),
            totalSubtitleLabel.bottomAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: -20),

            budgetProgressView.topAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: 12),
            budgetProgressView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            budgetProgressView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            pieChartCard.topAnchor.constraint(equalTo: budgetProgressView.bottomAnchor, constant: 12),
            pieChartCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            pieChartCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            pieChartView.topAnchor.constraint(equalTo: pieChartCard.topAnchor, constant: 16),
            pieChartView.centerXAnchor.constraint(equalTo: pieChartCard.centerXAnchor),
            pieChartView.widthAnchor.constraint(equalToConstant: 200),
            pieChartView.heightAnchor.constraint(equalToConstant: 200),

            legendStackView.topAnchor.constraint(equalTo: pieChartView.bottomAnchor, constant: 20),
            legendStackView.leadingAnchor.constraint(equalTo: pieChartCard.leadingAnchor, constant: 24),
            legendStackView.trailingAnchor.constraint(equalTo: pieChartCard.trailingAnchor, constant: -24),
            legendStackView.bottomAnchor.constraint(equalTo: pieChartCard.bottomAnchor, constant: -16),

            categoryBreakdownCard.topAnchor.constraint(equalTo: pieChartCard.bottomAnchor, constant: 12),
            categoryBreakdownCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryBreakdownCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryBreakdownCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),

            breakdownHeaderLabel.topAnchor.constraint(equalTo: categoryBreakdownCard.topAnchor, constant: 16),
            breakdownHeaderLabel.leadingAnchor.constraint(equalTo: categoryBreakdownCard.leadingAnchor, constant: 16),

            breakdownStackView.topAnchor.constraint(equalTo: breakdownHeaderLabel.bottomAnchor, constant: 12),
            breakdownStackView.leadingAnchor.constraint(equalTo: categoryBreakdownCard.leadingAnchor),
            breakdownStackView.trailingAnchor.constraint(equalTo: categoryBreakdownCard.trailingAnchor),
            breakdownStackView.bottomAnchor.constraint(equalTo: categoryBreakdownCard.bottomAnchor)
        ])
    }

    // MARK: - Data

    @objc private func reloadData() {
        loadData()
    }

    private func loadData() {
        expenses = CoreDataStack.shared.fetchExpensesForMonth(year: displayYear, month: displayMonth)
        updateUI()
    }

    private func updateUI() {
        let total = expenses.reduce(0) { $0 + $1.amount }
        let formatted = NumberFormatter.currency.string(from: NSNumber(value: total)) ?? "$0.00"
        totalAmountLabel.text = formatted

        let components = DateComponents(year: displayYear, month: displayMonth)
        let date = Calendar.current.date(from: components) ?? Date()
        totalSubtitleLabel.text = "Total spent in \(DateFormatter.monthYear.string(from: date))"

        // Update month nav
        monthNavigationView.updateTitle(DateFormatter.monthYear.string(from: date))

        // Budget progress
        budgetProgressView.update(spent: total)

        // Pie chart data
        var categoryTotals: [(ExpenseCategory, Double)] = []
        for cat in ExpenseCategory.allCases {
            let sum = expenses.filter { $0.category == cat.rawValue }.reduce(0) { $0 + $1.amount }
            if sum > 0 { categoryTotals.append((cat, sum)) }
        }
        let chartData = categoryTotals.map { PieSlice(color: $0.0.color, value: $0.1, label: $0.0.rawValue) }
        pieChartView.slices = chartData

        // Legend
        legendStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let rows = stride(from: 0, to: categoryTotals.count, by: 2).map {
            Array(categoryTotals[$0..<min($0+2, categoryTotals.count)])
        }
        for row in rows {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = 8
            for (cat, value) in row {
                let pct = total > 0 ? Int(round(value / total * 100)) : 0
                let item = LegendItemView(color: cat.color, name: cat.rawValue,
                                          amount: NumberFormatter.currency.string(from: NSNumber(value: value)) ?? "",
                                          percent: "\(pct)%")
                rowStack.addArrangedSubview(item)
            }
            // Pad if odd
            if row.count == 1 {
                rowStack.addArrangedSubview(UIView())
            }
            legendStackView.addArrangedSubview(rowStack)
        }

        // Breakdown
        breakdownStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let sorted = categoryTotals.sorted { $0.1 > $1.1 }
        for (i, (cat, value)) in sorted.enumerated() {
            let pct = total > 0 ? value / total : 0
            let row = CategoryBreakdownRow(category: cat, amount: value, percentage: pct, total: total)
            breakdownStackView.addArrangedSubview(row)
            if i < sorted.count - 1 {
                let sep = UIView()
                sep.backgroundColor = .separator
                sep.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
                breakdownStackView.addArrangedSubview(sep)
            }
        }

        if sorted.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "No expenses this month"
            emptyLabel.font = .systemFont(ofSize: 15)
            emptyLabel.textColor = .tertiaryLabel
            emptyLabel.textAlignment = .center
            emptyLabel.translatesAutoresizingMaskIntoConstraints = false
            breakdownStackView.addArrangedSubview(emptyLabel)
            emptyLabel.heightAnchor.constraint(equalToConstant: 60).isActive = true
        }
    }

    private func navigateMonth(_ delta: Int) {
        var components = DateComponents()
        components.year = displayYear
        components.month = displayMonth
        guard let current = Calendar.current.date(from: components),
              let next = Calendar.current.date(byAdding: .month, value: delta, to: current) else { return }
        displayYear = Calendar.current.component(.year, from: next)
        displayMonth = Calendar.current.component(.month, from: next)
        loadData()
    }
}

// MARK: - PieChartView

struct PieSlice {
    let color: UIColor
    let value: Double
    let label: String
}

final class PieChartView: UIView {
    var slices: [PieSlice] = [] {
        didSet { setNeedsDisplay() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }
    required init?(coder: NSCoder) { fatalError() }

    override func draw(_ rect: CGRect) {
        guard !slices.isEmpty else {
            // Empty state ring
            let path = UIBezierPath(arcCenter: CGPoint(x: rect.midX, y: rect.midY),
                                    radius: rect.width / 2 - 10,
                                    startAngle: 0, endAngle: .pi * 2, clockwise: true)
            path.lineWidth = 24
            UIColor.tertiarySystemFill.setStroke()
            path.stroke()
            return
        }

        let total = slices.reduce(0) { $0 + $1.value }
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = rect.width / 2 - 10
        let innerRadius = radius * 0.55
        var startAngle: CGFloat = -.pi / 2

        for slice in slices {
            let sweepAngle = CGFloat(slice.value / total) * .pi * 2
            let endAngle = startAngle + sweepAngle

            let path = UIBezierPath()
            path.move(to: center)
            path.addArc(withCenter: center, radius: radius,
                        startAngle: startAngle, endAngle: endAngle, clockwise: true)
            path.close()
            slice.color.setFill()
            path.fill()

            startAngle = endAngle
        }

        // Donut hole
        let holePath = UIBezierPath(arcCenter: center, radius: innerRadius,
                                     startAngle: 0, endAngle: .pi * 2, clockwise: true)
        (backgroundColor ?? .systemBackground).setFill()
        // Use the card background
        UIColor.secondarySystemGroupedBackground.setFill()
        holePath.fill()
    }
}

// MARK: - Supporting Views

final class MonthNavigationView: UIView {
    var onPrevious: (() -> Void)?
    var onNext: (() -> Void)?

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 17, weight: .semibold)
        l.textAlignment = .center
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        let prev = UIButton(type: .system)
        prev.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        prev.translatesAutoresizingMaskIntoConstraints = false
        prev.addTarget(self, action: #selector(prevTapped), for: .touchUpInside)

        let next = UIButton(type: .system)
        next.setImage(UIImage(systemName: "chevron.right"), for: .normal)
        next.translatesAutoresizingMaskIntoConstraints = false
        next.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)

        addSubview(prev)
        addSubview(next)
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            prev.leadingAnchor.constraint(equalTo: leadingAnchor),
            prev.centerYAnchor.constraint(equalTo: centerYAnchor),
            prev.widthAnchor.constraint(equalToConstant: 44),

            next.trailingAnchor.constraint(equalTo: trailingAnchor),
            next.centerYAnchor.constraint(equalTo: centerYAnchor),
            next.widthAnchor.constraint(equalToConstant: 44),

            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    func updateTitle(_ text: String) { titleLabel.text = text }
    @objc private func prevTapped() { onPrevious?() }
    @objc private func nextTapped() { onNext?() }
}

final class BudgetProgressView: UIView {
    private let card = AnalyticsCardView()
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .semibold)
        l.textColor = .secondaryLabel
        l.text = "BUDGET"
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    private let progressBar: UIProgressView = {
        let pv = UIProgressView(progressViewStyle: .default)
        pv.translatesAutoresizingMaskIntoConstraints = false
        pv.layer.cornerRadius = 3
        pv.clipsToBounds = true
        pv.trackTintColor = UIColor.systemFill
        return pv
    }()
    private let statusLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        return l
    }()
    private let noBudgetLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 14)
        l.textColor = .tertiaryLabel
        l.text = "No monthly budget set. Add one on the Add tab."
        l.numberOfLines = 0
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        card.translatesAutoresizingMaskIntoConstraints = false
        addSubview(card)
        card.addSubview(titleLabel)
        card.addSubview(progressBar)
        card.addSubview(statusLabel)
        card.addSubview(noBudgetLabel)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: topAnchor),
            card.leadingAnchor.constraint(equalTo: leadingAnchor),
            card.trailingAnchor.constraint(equalTo: trailingAnchor),
            card.bottomAnchor.constraint(equalTo: bottomAnchor),

            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),

            progressBar.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            progressBar.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            progressBar.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            progressBar.heightAnchor.constraint(equalToConstant: 8),

            statusLabel.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            statusLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),

            noBudgetLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            noBudgetLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            noBudgetLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            noBudgetLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    func update(spent: Double) {
        let hasBudget = BudgetManager.hasBudget
        progressBar.isHidden = !hasBudget
        statusLabel.isHidden = !hasBudget
        noBudgetLabel.isHidden = hasBudget

        guard hasBudget else { return }
        let budget = BudgetManager.monthlyBudget
        let pct = Float(BudgetManager.budgetPercentage(totalSpend: spent))
        progressBar.progress = pct
        let exceeded = BudgetManager.isBudgetExceeded(totalSpend: spent)
        progressBar.progressTintColor = exceeded ? .systemRed : .systemGreen
        let spentStr = NumberFormatter.currency.string(from: NSNumber(value: spent)) ?? ""
        let budgetStr = NumberFormatter.currency.string(from: NSNumber(value: budget)) ?? ""
        statusLabel.text = "\(spentStr) of \(budgetStr) (\(Int(pct * 100))%)"
        statusLabel.textColor = exceeded ? .systemRed : .secondaryLabel
    }
}

final class AnalyticsCardView: UIView {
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

final class LegendItemView: UIView {
    init(color: UIColor, name: String, amount: String, percent: String) {
        super.init(frame: .zero)
        let dot = UIView()
        dot.translatesAutoresizingMaskIntoConstraints = false
        dot.backgroundColor = color
        dot.layer.cornerRadius = 5
        dot.widthAnchor.constraint(equalToConstant: 10).isActive = true
        dot.heightAnchor.constraint(equalToConstant: 10).isActive = true

        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.font = .systemFont(ofSize: 13)
        nameLabel.textColor = .label

        let amtLabel = UILabel()
        amtLabel.text = "\(amount) (\(percent))"
        amtLabel.font = .systemFont(ofSize: 12)
        amtLabel.textColor = .secondaryLabel

        let textStack = UIStackView(arrangedSubviews: [nameLabel, amtLabel])
        textStack.axis = .vertical
        textStack.spacing = 1

        let hStack = UIStackView(arrangedSubviews: [dot, textStack])
        hStack.translatesAutoresizingMaskIntoConstraints = false
        hStack.axis = .horizontal
        hStack.alignment = .center
        hStack.spacing = 8

        addSubview(hStack)
        NSLayoutConstraint.activate([
            hStack.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            hStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            hStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            hStack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

final class CategoryBreakdownRow: UIView {
    init(category: ExpenseCategory, amount: Double, percentage: Double, total: Double) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIView()
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.backgroundColor = category.color.withAlphaComponent(0.15)
        iconView.layer.cornerRadius = 8
        iconView.widthAnchor.constraint(equalToConstant: 32).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 32).isActive = true

        let icon = UIImageView(image: UIImage(systemName: category.icon))
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.tintColor = category.color
        icon.contentMode = .scaleAspectFit
        iconView.addSubview(icon)
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 18),
            icon.heightAnchor.constraint(equalToConstant: 18)
        ])

        let nameLabel = UILabel()
        nameLabel.text = category.rawValue
        nameLabel.font = .systemFont(ofSize: 15)
        nameLabel.textColor = .label

        let bar = UIProgressView(progressViewStyle: .default)
        bar.progress = Float(percentage)
        bar.progressTintColor = category.color
        bar.trackTintColor = .systemFill
        bar.layer.cornerRadius = 2
        bar.clipsToBounds = true

        let leftStack = UIStackView(arrangedSubviews: [nameLabel, bar])
        leftStack.axis = .vertical
        leftStack.spacing = 4

        let amtLabel = UILabel()
        let amtStr = NumberFormatter.currency.string(from: NSNumber(value: amount)) ?? ""
        amtLabel.text = amtStr
        amtLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        amtLabel.textColor = .label
        amtLabel.textAlignment = .right

        let hStack = UIStackView(arrangedSubviews: [iconView, leftStack, amtLabel])
        hStack.translatesAutoresizingMaskIntoConstraints = false
        hStack.axis = .horizontal
        hStack.alignment = .center
        hStack.spacing = 12

        addSubview(hStack)
        NSLayoutConstraint.activate([
            hStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            hStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            hStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            hStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            amtLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 70)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}
