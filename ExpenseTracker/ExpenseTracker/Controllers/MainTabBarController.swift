import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
        setupAppearance()
        CoreDataStack.shared.seedSampleDataIfNeeded()
    }

    private func setupTabs() {
        let addVC = UINavigationController(rootViewController: AddExpenseViewController())
        addVC.tabBarItem = UITabBarItem(title: "Add Expense",
                                        image: UIImage(systemName: "plus.circle"),
                                        selectedImage: UIImage(systemName: "plus.circle.fill"))

        let listVC = UINavigationController(rootViewController: ExpenseListViewController())
        listVC.tabBarItem = UITabBarItem(title: "Expenses",
                                         image: UIImage(systemName: "list.bullet"),
                                         selectedImage: UIImage(systemName: "list.bullet"))

        let analyticsVC = UINavigationController(rootViewController: AnalyticsViewController())
        analyticsVC.tabBarItem = UITabBarItem(title: "Analytics",
                                              image: UIImage(systemName: "chart.pie"),
                                              selectedImage: UIImage(systemName: "chart.pie.fill"))

        viewControllers = [addVC, listVC, analyticsVC]
        selectedIndex = 1
    }

    private func setupAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        tabBar.tintColor = .systemIndigo
    }
}
