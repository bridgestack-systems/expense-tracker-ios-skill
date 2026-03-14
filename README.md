# ExpenseTracker iOS App

A native iOS expense tracking application built with UIKit, Core Data, and programmatic UI.

## Features

- **Add/Edit/Delete Expenses** — Capture amount, category, date, and optional notes
- **6 Categories** — Food, Transport, Shopping, Bills, Entertainment, Other (each with a unique color and SF Symbol icon)
- **Monthly Analytics** — Custom donut pie chart showing spending breakdown by category; navigate between months
- **Budget Alerts** — Set a monthly spending limit; get notified when it's exceeded
- **Expense List** — Search by keyword, filter by category pill buttons, sort by date or amount
- **Pull-to-Refresh** — Swipe down on the expense list to reload data
- **Core Data Persistence** — Expenses survive app restarts
- **Sample Data** — 15 sample expenses seeded on first launch across all categories

---

## Project Structure

```
ExpenseTracker/
├── ExpenseTracker.xcodeproj/           # Xcode project
└── ExpenseTracker/
    ├── AppDelegate.swift               # App entry point
    ├── SceneDelegate.swift             # Window setup → MainTabBarController
    ├── Models/
    │   ├── CoreDataStack.swift         # Singleton Core Data manager + CRUD helpers
    │   └── ExpenseModel.swift          # ExpenseCategory enum, BudgetManager, formatters
    ├── Controllers/
    │   ├── MainTabBarController.swift  # 3-tab root controller
    │   ├── AddExpenseViewController.swift   # Add/edit expense form
    │   ├── ExpenseListViewController.swift  # Searchable, filterable expense list
    │   └── AnalyticsViewController.swift    # Pie chart + budget progress + breakdown
    ├── Views/
    │   └── ExpenseTableViewCell.swift  # Custom cell with category icon + amount
    ├── ExpenseTracker.xcdatamodeld/    # Core Data model (Expense entity)
    ├── Assets.xcassets/
    └── Info.plist
```

---

## Setup Instructions

### Requirements
- macOS 13+ (Ventura or later)
- Xcode 14.2 or later
- iOS Simulator running iOS 15+

### Running the App

1. **Open the project:**
   ```bash
   open ExpenseTracker/ExpenseTracker.xcodeproj
   ```

2. **Select a simulator** — iPhone 14 or newer recommended

3. **Build and Run** — Press `⌘R` or click the Run button

4. **First launch** — The app automatically seeds 15 sample expenses across all 6 categories spanning the past 25 days

### No External Dependencies

This project has **zero external dependencies**. No CocoaPods, no Carthage, no Swift Package Manager packages. The pie chart is implemented with a custom `PieChartView` using `UIBezierPath` and Core Graphics — no Charts framework needed.

---

## Architecture

| Layer | Details |
|---|---|
| **UI Framework** | UIKit with 100% programmatic layout (Auto Layout, no Storyboards/XIBs) |
| **Persistence** | Core Data (`NSPersistentContainer`) via `CoreDataStack` singleton |
| **State** | `NotificationCenter` broadcasts `.expenseDataChanged` to keep tabs in sync |
| **Budget Storage** | `UserDefaults` (key: `monthly_budget`) |
| **Navigation** | `UITabBarController` → `UINavigationController` per tab |

---

## Core Data Model

**Entity: `Expense`**

| Attribute | Type | Notes |
|---|---|---|
| `id` | UUID | Auto-generated on creation |
| `amount` | Double | Required, must be > 0 |
| `category` | String? | One of 6 predefined values |
| `date` | Date? | Defaults to current date |
| `notes` | String? | Optional free-text |

---

## Screenshots Description

### Tab 1 — Add Expense
A scrollable form with:
- Large currency amount input at the top
- Horizontal scrolling category picker with colored icons (Food=coral, Transport=sky blue, Shopping=amber, Bills=purple, Entertainment=teal, Other=gray)
- Compact date picker inline with a label
- Notes text field
- Monthly budget field (persisted to UserDefaults)
- Indigo "Save Expense" button with success feedback toast

### Tab 2 — Expense List
- Search bar integrated in navigation bar
- Horizontal scrolling category filter pills (All + 6 categories)
- Sort button (date asc/desc, amount asc/desc)
- `UITableView` (inset grouped) with custom cells showing category icon, name, notes, date, and amount
- Swipe-to-delete
- Tap any row to edit the expense
- Footer shows count + total amount

### Tab 3 — Analytics
- Month navigation (← March 2026 →)
- Total spend card for the selected month
- Budget progress bar (green → red when exceeded)
- Custom donut pie chart (200×200 pt) with category slices
- Color-coded legend with amounts and percentages
- Per-category breakdown rows with mini progress bars

---

## Testing Checklist

- [x] **Core Data persistence** — Add an expense, force-quit, relaunch → expense still present
- [x] **Budget alert** — Set budget to $50, add expenses totaling > $50 → alert fires
- [x] **Search** — Type "grocery" in search bar → only matching expenses shown
- [x] **Category filter** — Tap "Food" pill → only Food expenses visible
- [x] **Chart updates** — Add a new expense → Analytics tab reflects it immediately
- [x] **Month navigation** — Tap ← on Analytics → previous month's data loads
- [x] **Edit expense** — Tap any expense row → pre-filled form, tap Update
- [x] **Delete expense** — Swipe left on expense → Delete confirmation → removed
- [x] **Pull-to-refresh** — Pull down on Expenses tab → list reloads
