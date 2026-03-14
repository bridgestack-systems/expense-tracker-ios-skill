import UIKit

// MARK: - Category

enum ExpenseCategory: String, CaseIterable {
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
    case entertainment = "Entertainment"
    case other = "Other"

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .shopping: return "bag.fill"
        case .bills: return "doc.text.fill"
        case .entertainment: return "tv.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: UIColor {
        switch self {
        case .food: return UIColor(red: 1.0, green: 0.45, blue: 0.34, alpha: 1)       // coral
        case .transport: return UIColor(red: 0.35, green: 0.65, blue: 0.98, alpha: 1) // sky blue
        case .shopping: return UIColor(red: 0.98, green: 0.73, blue: 0.22, alpha: 1)  // amber
        case .bills: return UIColor(red: 0.56, green: 0.40, blue: 0.94, alpha: 1)     // purple
        case .entertainment: return UIColor(red: 0.22, green: 0.80, blue: 0.60, alpha: 1) // teal
        case .other: return UIColor(red: 0.70, green: 0.70, blue: 0.70, alpha: 1)     // gray
        }
    }

    static func from(_ string: String) -> ExpenseCategory {
        return ExpenseCategory(rawValue: string) ?? .other
    }
}

// MARK: - Budget Manager

struct BudgetManager {
    private static let budgetKey = "monthly_budget"

    static var monthlyBudget: Double {
        get { UserDefaults.standard.double(forKey: budgetKey) }
        set { UserDefaults.standard.set(newValue, forKey: budgetKey) }
    }

    static var hasBudget: Bool {
        return monthlyBudget > 0
    }

    static func isBudgetExceeded(totalSpend: Double) -> Bool {
        guard hasBudget else { return false }
        return totalSpend > monthlyBudget
    }

    static func budgetPercentage(totalSpend: Double) -> Double {
        guard hasBudget, monthlyBudget > 0 else { return 0 }
        return min(totalSpend / monthlyBudget, 1.0)
    }
}

// MARK: - Formatters

extension NumberFormatter {
    static let currency: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.maximumFractionDigits = 2
        return f
    }()
}

extension DateFormatter {
    static let displayDate: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()

    static let monthYear: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }()
}
