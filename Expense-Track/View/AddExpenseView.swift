import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var title: String = ""
    @State private var date: Date = .init()
    @State private var amount: Double = 0
    @State private var category: Category?
    @State private var subTitle: String = ""
    
    @Query(animation: .snappy) private var allCategories: [Category]
    
    var body: some View {
        NavigationStack {
            List {
                Section("Title") {
                    TextField("Magic Keyboard", text: $title)
                }
                
                Section("Description") {
                    TextField("Bought a Magic Keyboard at Apple!", text: $subTitle)
                }
                
                Section("Amount Spent") {
                    HStack(spacing: 8) {
                        Text("₹")
                            .fontWeight(.semibold)
                        TextField("0.00", value: $amount, format: .number.precision(.fractionLength(0...2)))
                            #if os(iOS)
                            .keyboardType(UIKeyboardType.decimalPad)
                            #endif
                    }
                }
                
                Section("Date") {
                    DatePicker("", selection: $date, displayedComponents: [.date])
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                }
                
                if !allCategories.isEmpty {
                        LabeledContent("Category") {
                            Picker("", selection: $category) {
                                // by defeault None in categories
                                Text("None").tag(Optional<Category>.none)
                                ForEach(allCategories) { cat in
                                    Text(cat.categoryName).tag(Optional(cat))
                                }
                            }
                            .pickerStyle(.menu)
                    }
                }
            }
            .navigationTitle("Add Expense")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .tint(.red)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add", action: addExpense)
                        .disabled(isADDButtonDisabled)
                }
                #else
                // macOS toolbar placements
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .tint(.red)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", action: addExpense)
                        .disabled(isADDButtonDisabled)
                }
                #endif
            }
        }
    }
    // Disable Add button untill all data is filled
    var isADDButtonDisabled: Bool {
        return title.isEmpty ||
        subTitle.isEmpty ||
        amount.isZero
    }
    
    func addExpense() {
        // TODO: Implement save logic
        let expense = Expense(title: title, subTitle: subTitle, amount: amount, date: date, category: category)
        context.insert(expense)
        dismiss()
    }
}

#Preview {
    AddExpenseView()
}
