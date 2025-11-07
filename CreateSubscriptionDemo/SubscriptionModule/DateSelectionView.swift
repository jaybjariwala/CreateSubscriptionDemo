//
//  DateSelectionView.swift
//  CreateSubscriptionDemo
//
//  Created by Jay Jariwala on 07/11/25.
//

import SwiftUI

struct DateSelectionView: View {
    @Environment(\.dismiss) var dismiss
    
    // Binding to the parent's date variable
    @Binding var selectedDate: Date
    
    // Local state to track selection before confirmation
    @State private var tempSelectedDate: Date
    
    // Callback function to send data back to the parent
    var onSelectDate: (Date) -> Void
    
    // Custom initializer to initialize the local state from the binding
    init(selectedDate: Binding<Date>, onSelectDate: @escaping (Date) -> Void) {
        self._selectedDate = selectedDate
        self.onSelectDate = onSelectDate
        // Initialize local state with the current bound value
        self._tempSelectedDate = State(initialValue: selectedDate.wrappedValue)
    }

    var body: some View {
        // Use NavigationStack to get the native toolbar
        NavigationStack {
            // The actual DatePicker
            DatePicker(
                "Start Date",
                selection: $tempSelectedDate,
                displayedComponents: .date
            )
            .datePickerStyle(.wheel) // Matches the appearance in the screenshot
            .labelsHidden()
            .frame(maxWidth: .infinity) // Ensure it fills the width
            
            Spacer() // Push the picker to the top
            
            // --- Native Toolbar (Same as other sheets) ---
            .navigationTitle("Start Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Done Button
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        // 1. Call the closure to update the parent view
                        onSelectDate(tempSelectedDate)
                        
                        // 2. Dismiss the sheet
                        dismiss()
                    }
                    .tint(Color("PrimaryBlue"))
                }
            }
        }
        // Setting presentation height to match content
        .presentationDetents([.height(350)])
        .padding(.top)
    }
}

// --- Preview ---
#Preview {
    DateSelectionView(selectedDate: .constant(Date())) { newDate in
        print("Selected Date (on Done): \(newDate)")
    }
}
