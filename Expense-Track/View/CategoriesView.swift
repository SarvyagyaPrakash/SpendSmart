//
//  CategoriesView.swift
//  Expense-Track
//
//  Created by Sarvyagya Prakash on 15/12/25.
//

import SwiftUI
import SwiftData

struct CategoriesView: View {
    @Query(animation: .snappy) private var allCategories: [Category]
    @Environment(\.modelContext) private var context
    @State private var categoryName: String = ""

    @State private var deleteRequest: Bool = false
    @State private var requestedCategory: Category?

    @State private var addCategory: Bool = false
    @State private var expandedID: PersistentIdentifier? = nil

    var body: some View {
        NavigationStack {
            List {
                let sortedCategories = allCategories.sorted { ($0.expenses?.count ?? 0) > ($1.expenses?.count ?? 0) }
                ForEach(sortedCategories) { category in
                    DisclosureGroup(isExpanded: Binding(
                        get: { expandedID == category.persistentModelID },
                        set: { isOpen in expandedID = isOpen ? category.persistentModelID : nil }
                    )) {
                        if let expenses = category.expenses, !expenses.isEmpty {
                            LazyVStack(spacing: 8) {
                                ForEach(expenses) { expense in
                                    ExpenseCardView(expense: expense, displayTag: false)
                                }
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        } else {
                            ContentUnavailableView {
                                Label("No Expenses", systemImage: "tray.fill")
                            }
                            .transition(.opacity)
                        }
                    } label: {
                        CategoryRow(title: category.categoryName, count: category.expenses?.count ?? 0)
                    }
                    .contentTransition(.opacity)
                    .animation(.snappy, value: expandedID)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            requestedCategory = category
                            deleteRequest.toggle()
                        } label: {
                            Image(systemName: "trash")
                        }
                        .tint(.red)
                    }
                }
            }
            .navigationTitle("Categories")
            .overlay {
                if allCategories.isEmpty {
                    ContentUnavailableView {
                        Label("No Categories", systemImage: "tray.fill")
                    }
                }
            }
            .toolbar {
                #if os(macOS)
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        addCategory.toggle()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
                #else
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        addCategory.toggle()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
                #endif
            }
            .sheet(isPresented: $addCategory) {
                categoryName = ""
            } content: {
                NavigationStack {
                    List {
                        Section("Title") {
                            TextField("General", text: $categoryName)
                        }
                    }
                    .navigationTitle("Category Name")
                    #if !os(macOS)
                    .navigationBarTitleDisplayMode(.inline)
                    #endif
                    .toolbar {
                        #if os(macOS)
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                addCategory = false
                            }
                            .tint(.red)
                        }
                        #else
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Cancel") {
                                addCategory = false
                            }
                            .tint(.red)
                        }
                        #endif

                        #if os(macOS)
                        ToolbarItem(placement: .primaryAction) {
                            Button("Add") {
                                let category = Category(categoryName: categoryName)
                                context.insert(category)
                                categoryName = ""
                                addCategory = false
                            }
                            .disabled(categoryName.isEmpty)
                        }
                        #else
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Add") {
                                let category = Category(categoryName: categoryName)
                                context.insert(category)
                                categoryName = ""
                                addCategory = false
                            }
                            .disabled(categoryName.isEmpty)
                        }
                        #endif
                    }
                }
                .presentationDetents([.height(180)])
                .presentationCornerRadius(20)
                .interactiveDismissDisabled()
            }
        }
        .alert(
            "If you delete a category, all the associated expenses will be deleted too.",
            isPresented: $deleteRequest
        ) {
            Button(role: .destructive) {
                if let requestedCategory {
                    context.delete(requestedCategory)
                    self.requestedCategory = nil
                }
            } label: {
                Text("Delete")
            }

            Button(role: .cancel) {
                requestedCategory = nil
            } label: {
                Text("Cancel")
            }
        }
    }
}

private struct CategoryRow: View {
    let title: String
    let count: Int
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            if count > 0 {
                Text("\(count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .transition(.opacity)
            }
        }
        .contentTransition(.opacity)
    }
}

#Preview {
    CategoriesView()
}
