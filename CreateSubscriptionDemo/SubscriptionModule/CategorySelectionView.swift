//
//  CategorySelectionView.swift
//  CreateSubscriptionDemo
//
//  Created by Jay Jariwala on 07/11/25.
//

import SwiftUI

// --- 1. Category Model ---
struct Category: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let iconName: String
    let iconColor: Color
}

// Data matching the screenshot/common use cases
let dummyCategories: [Category] = [
    Category(name: "Subscription", iconName: "arrow.clockwise", iconColor: .orange),
    Category(name: "Utility", iconName: "wrench.adjustable.fill", iconColor: .gray),
    Category(name: "Card Payment", iconName: "creditcard.fill", iconColor: .green),
    Category(name: "Loan", iconName: "dollarsign.circle.fill", iconColor: .blue),
    Category(name: "Rent", iconName: "house.fill", iconColor: .brown),
    Category(name: "Food", iconName: "fork.knife", iconColor: .red),
    Category(name: "Travel", iconName: "airplane", iconColor: .cyan),
    Category(name: "Health", iconName: "heart.text.square.fill", iconColor: .pink)
]

// --- 2. Custom View: CategoryCell ---
struct CategoryCell: View {
    let category: Category
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: category.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundColor(category.iconColor)
            
            Text(category.name)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            // Checkmark indicator
            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }
}

// --- 3. Main Sheet View ---
struct CategorySelectionView: View {
    @Environment(\.dismiss) var dismiss
    
    // Binding to the parent's currently selected category name
    @Binding var selectedCategoryName: String
    
    // Local state to track selection before confirmation
    @State private var tempSelectedName: String
    
    // Callback function to send data back to the parent (not strictly needed here, but good practice)
    var onSelectCategory: (String) -> Void
    
    // Custom initializer to initialize the local state from the binding
    init(selectedCategoryName: Binding<String>, onSelectCategory: @escaping (String) -> Void) {
        self._selectedCategoryName = selectedCategoryName
        self.onSelectCategory = onSelectCategory
        // Initialize local state with the current bound value
        self._tempSelectedName = State(initialValue: selectedCategoryName.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            VStack {
                List {
                    ForEach(dummyCategories) { category in
                        Button(action: {
                            // 1. Only update the local temporary state on tap
                            tempSelectedName = category.name
                        }) {
                            CategoryCell(
                                category: category,
                                isSelected: category.name == tempSelectedName
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
                .navigationTitle("Category")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    // Toolbar items are placed here for the DONE/CANCEL functionality
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            // 1. Call the closure to update the parent view
                            onSelectCategory(tempSelectedName)
                            
                            // 2. Dismiss the sheet
                            dismiss()
                        }
                        .tint(Color("PrimaryBlue"))
                    }
                }
                .navigationTitle("") // Empty title to rely on the custom text above
                .navigationBarTitleDisplayMode(.inline)
            }
        }
        .padding(.top, 10)
    }
}

// --- Preview ---
#Preview {
    CategorySelectionView(selectedCategoryName: .constant("Utility")) { name in
        print("Selected Category: \(name)")
    }
}
