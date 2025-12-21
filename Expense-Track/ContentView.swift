//
//  ContentView.swift
//  Expense-Track
//
//  Created by Sarvyagya Prakash on 15/12/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var currentTab: String = "Expenses"

    var body: some View {
        TabView(selection: $currentTab){
            ExpensesView(currentTab: $currentTab)
                .tag("Expenses")
                .tabItem{
                    Image(systemName: "creditcard.fill")
                    Text("Expenses")
                }
            
            CategoriesView()
                .tag("Categories")
                .tabItem{
                    Image(systemName: "list.clipboard.fill")
                    Text("Categories")
                }
            
        }
    }
}

#Preview {
    ContentView()
}
