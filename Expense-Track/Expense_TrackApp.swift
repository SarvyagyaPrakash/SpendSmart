//
//  Expense_TrackApp.swift
//  Expense-Track
//
//  Created by Sarvyagya Prakash on 15/12/25.
//

import SwiftUI
import SwiftData

@main
struct Expense_TrackApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Expense.self, Category.self])
    }
}
