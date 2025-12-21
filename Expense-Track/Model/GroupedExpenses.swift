//
//  GroupedExpenses.swift
//  Expense-Track
//
//  Created by Sarvyagya Prakash on 15/12/25.
//

import SwiftUI

struct GroupedExpenses: Identifiable{
    var id: UUID = .init()
    var date: Date
    var expenses: [Expense]
    
    var groupTitle: String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date){
            return "Today!"
        }else if calendar.isDateInYesterday(date){
            return "Yesterday."
        } else{
            return date.formatted(date: .abbreviated, time: .omitted)
        }
    }
}
