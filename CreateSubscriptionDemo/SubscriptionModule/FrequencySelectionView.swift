//
//  FrequencySelectionView.swift
//  CreateSubscriptionDemo
//
//  Created by Jay Jariwala on 07/11/25.
//

import SwiftUI

// --- 1. Frequency Data ---
let frequencyOptions: [String] = ["Weekly", "Monthly", "Annually"]

// --- 2. Main Sheet View ---
struct FrequencySelectionView: View {
    @Environment(\.dismiss) var dismiss
    
    // Binding to the parent's frequency string
    @Binding var selectedFrequency: String
    
    // Callback function to send data back to the parent
    var onSelectFrequency: (String) -> Void
    
    // Local state to track selection before confirmation
    @State private var tempSelectedFrequency: String
    
    // Custom initializer to initialize the local state from the binding
    init(selectedFrequency: Binding<String>, onSelectFrequency: @escaping (String) -> Void) {
        self._selectedFrequency = selectedFrequency
        self.onSelectFrequency = onSelectFrequency
        // Initialize local state with the current bound value
        self._tempSelectedFrequency = State(initialValue: selectedFrequency.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(frequencyOptions, id: \.self) { option in
                    Button(action: {
                        // 1. Only update the local temporary state on tap
                        tempSelectedFrequency = option
                    }) {
                        HStack {
                            Text(option)
                                .foregroundColor(.primary)
                            Spacer()
                            
                            // Checkmark indicator
                            if option == tempSelectedFrequency {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain) // Use .plain to avoid tinting text
                }
            }
            .listStyle(.plain)
            .navigationTitle("Frequency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // "Done" button to confirm selection
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        // 1. Call the closure to update the parent view
                        onSelectFrequency(tempSelectedFrequency)
                        
                        // 2. Dismiss the sheet
                        dismiss()
                    }
                    .tint(Color("PrimaryBlue"))
                }
            }
        }
        .padding(.top)
        // Set a presentation height
        .presentationDetents([.height(280)])
    }
}

// --- Preview ---
#Preview {
    FrequencySelectionView(selectedFrequency: .constant("Weekly")) { newFrequency in
        print("Selected Frequency: \(newFrequency)")
    }
}
