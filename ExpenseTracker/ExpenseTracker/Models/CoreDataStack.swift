import CoreData
import UIKit

final class CoreDataStack {

    static let shared = CoreDataStack()
    private init() {}

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "ExpenseTracker")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("CoreData store failed to load: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()

    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }

    func saveContext() {
        let context = persistentContainer.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            let nsError = error as NSError
            print("CoreData save error: \(nsError), \(nsError.userInfo)")
        }
    }

    // MARK: - Expense CRUD

    func createExpense(amount: Double, category: String, date: Date, notes: String) -> Expense {
        let expense = Expense(context: context)
        expense.id = UUID()
        expense.amount = amount
        expense.category = category
        expense.date = date
        expense.notes = notes
        saveContext()
        return expense
    }

    func fetchExpenses(predicate: NSPredicate? = nil,
                       sortDescriptors: [NSSortDescriptor]? = nil) -> [Expense] {
        let request: NSFetchRequest<Expense> = Expense.fetchRequest()
        request.predicate = predicate
        request.sortDescriptors = sortDescriptors ?? [NSSortDescriptor(key: "date", ascending: false)]
        do {
            return try context.fetch(request)
        } catch {
            print("Fetch error: \(error)")
            return []
        }
    }

    func fetchExpensesForMonth(year: Int, month: Int) -> [Expense] {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        components.hour = 0
        components.minute = 0
        components.second = 0
        let calendar = Calendar.current
        guard let startDate = calendar.date(from: components),
              let endDate = calendar.date(byAdding: .month, value: 1, to: startDate) else {
            return []
        }
        let predicate = NSPredicate(format: "date >= %@ AND date < %@",
                                    startDate as NSDate, endDate as NSDate)
        return fetchExpenses(predicate: predicate)
    }

    func deleteExpense(_ expense: Expense) {
        context.delete(expense)
        saveContext()
    }

    func updateExpense(_ expense: Expense, amount: Double, category: String,
                       date: Date, notes: String) {
        expense.amount = amount
        expense.category = category
        expense.date = date
        expense.notes = notes
        saveContext()
    }

    // MARK: - Sample Data

    func seedSampleDataIfNeeded() {
        let existing = fetchExpenses()
        guard existing.isEmpty else { return }

        let calendar = Calendar.current
        let now = Date()

        let samples: [(Double, String, Int, String)] = [
            (45.50, "Food", -2, "Grocery shopping"),
            (12.00, "Transport", -3, "Uber ride"),
            (89.99, "Shopping", -5, "New shirt"),
            (120.00, "Bills", -7, "Electricity bill"),
            (35.00, "Entertainment", -8, "Cinema tickets"),
            (22.50, "Food", -9, "Restaurant lunch"),
            (8.00, "Transport", -10, "Bus pass top-up"),
            (299.00, "Shopping", -12, "Online order"),
            (65.00, "Bills", -14, "Internet bill"),
            (18.00, "Entertainment", -15, "Streaming subscription"),
            (55.00, "Food", -16, "Weekly groceries"),
            (14.00, "Transport", -18, "Taxi"),
            (42.00, "Other", -20, "Birthday gift"),
            (9.99, "Entertainment", -22, "App purchase"),
            (180.00, "Bills", -25, "Phone bill")
        ]

        for (amount, category, dayOffset, notes) in samples {
            let date = calendar.date(byAdding: .day, value: dayOffset, to: now) ?? now
            _ = createExpense(amount: amount, category: category, date: date, notes: notes)
        }
    }
}
