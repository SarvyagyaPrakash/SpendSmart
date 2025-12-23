//
//  ExpensesView.swift
//  Expense-Track
//
//  Created by Sarvyagya Prakash on 15/12/25.
//

import SwiftUI
import SwiftData

struct ExpensesView: View {

    // Current selected tab (passed from parent)
    @Binding var currentTab: String

    // Fetch expenses from SwiftData, sorted by date (latest first)
    @Query(
        sort: [SortDescriptor(\Expense.date, order: .reverse)],
        animation: .snappy
    )
    private var allExpenses: [Expense]

    // SwiftData context for delete operations
    @Environment(\.modelContext) private var context

    // Grouped data used by the List
    @State private var groupedExpenses: [GroupedExpenses] = []
    @State private var originalGroupedExpenses: [GroupedExpenses] = []

    // Sheet + search state
    @State private var addExpense: Bool = false
    @State private var searchText: String = ""

    // MARK: - Expense Row
    // Extracted as a function to keep List simple and compiler-friendly
    @ViewBuilder
    private func expenseRow(_ expense: Expense, in group: GroupedExpenses) -> some View {
        ExpenseCardView(expense: expense)
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button {
                    handleDelete(expense: expense, in: group)
                } label: {
                    Image(systemName: "trash")
                }
                .tint(.red)
            }
    }

    // MARK: - Main View
    var body: some View {
        NavigationStack {
            expensesList                           // ⬅ extracted List
                #if os(iOS)
                .searchable(
                    text: $searchText,
                    placement: .navigationBarDrawer,
                    prompt: Text("Search")
                )
                #else
                .searchable(
                    text: $searchText,
                    prompt: Text("Search")
                )
                #endif
                .overlay { emptyStateView }        // ⬅ extracted overlay
                .toolbar { toolbarContent }        // ⬅ extracted toolbar
        }
        // Search text change handler
        .onChange(of: searchText, initial: false, handleSearchChange)

        // Database change handler
        .onChange(of: allExpenses, initial: true, handleExpensesChange)

        // Add expense sheet
        .sheet(isPresented: $addExpense) {
            AddExpenseView()
                .interactiveDismissDisabled()
        }
    }

    // MARK: - Expenses List
    // Breaking this out is the MAIN fix for the compiler error
    private var expensesList: some View {
        List {
            ForEach(groupedExpenses, id: \.id) { group in
                Section {
                    ForEach(group.expenses, id: \.id) { expense in
                        expenseRow(expense, in: group)
                    }
                } header: {
                    Text(group.groupTitle)
                }
            }
        }
    }

    // MARK: - Empty State Overlay
    // @ViewBuilder avoids explicit type erasure
    @ViewBuilder
    private var emptyStateView: some View {
        if allExpenses.isEmpty || groupedExpenses.isEmpty {
            ContentUnavailableView {
                Label("No Expenses Yet", systemImage: "tray.fill")
            }
        }
    }

    // MARK: - Toolbar
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: {
#if os(iOS)
            .topBarTrailing
#else
            .primaryAction
#endif
        }()) {
            Button {
                addExpense.toggle()
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
            }
        }
    }

    // MARK: - onChange Handlers
    // Moving closures into functions dramatically reduces type-check load

    private func handleSearchChange(oldValue: String, newValue: String) {
        if !newValue.isEmpty {
            filterExpensees(newValue)
        } else {
            groupedExpenses = originalGroupedExpenses
        }
    }

    private func handleExpensesChange(oldValue: [Expense], newValue: [Expense]) {
        if newValue.count > oldValue.count ||
            groupedExpenses.isEmpty ||
            currentTab == "Categories" {
            createGroupedExpenses(newValue)
        }
    }

    // MARK: - Filtering
    @MainActor
    func filterExpensees(_ text: String) {
        let query = text.lowercased()

        let filteredExpenses = originalGroupedExpenses.compactMap { group -> GroupedExpenses? in
            let expenses = group.expenses.filter {
                $0.title.lowercased().contains(query)
            }
            return expenses.isEmpty ? nil : .init(date: group.date, expenses: expenses)
        }

        groupedExpenses = filteredExpenses
    }

    // MARK: - Delete Logic
    private func handleDelete(expense: Expense, in group: GroupedExpenses) {
        context.delete(expense)

        withAnimation {
            if let index = groupedExpenses.firstIndex(where: { $0.id == group.id }) {
                groupedExpenses[index].expenses.removeAll { $0.id == expense.id }

                // Remove entire section if empty
                if groupedExpenses[index].expenses.isEmpty {
                    groupedExpenses.remove(at: index)
                }
            }
        }
    }

    // MARK: - Grouping Logic
    @MainActor
    func createGroupedExpenses(_ expenses: [Expense]) {

        // Group expenses by day/month/year
        let groupedDict = Dictionary(grouping: expenses) { expense in
            Calendar.current.dateComponents([.day, .month, .year], from: expense.date)
        }

        // Sort groups by date (latest first)
        let sortedDict = groupedDict.sorted {
            let calendar = Calendar.current
            let date1 = calendar.date(from: $0.key) ?? .init()
            let date2 = calendar.date(from: $1.key) ?? .init()
            return date1 > date2
        }

        groupedExpenses = sortedDict.compactMap {
            let date = Calendar.current.date(from: $0.key) ?? .init()
            return .init(date: date, expenses: $0.value)
        }

        // Preserve original data for search reset
        originalGroupedExpenses = groupedExpenses
    }
}

#Preview {
    ContentView()
}
