//
//  CreateSubscriptionView.swift
//  CreateSubscriptionDemo
//
//  Created by Jay Jariwala on 07/11/25.
//

import SwiftUI

// --- Main View ---
struct CreateSubscriptionView: View {
    
    // --- State Variables ---
    @State private var name: String = "Choose a service"
    @State private var amount: Double = 0.0
    @State private var category: String = "Subscription"
    @State private var startDate: Date = Date()
    @State private var frequency: String = "Weekly"
    @State private var isActive: Bool = true
    
    // Sheet presentation states
    @State private var showingServiceSheet: Bool = false
    @State private var showingCategorySheet: Bool = false
    @State private var showingDateSheet: Bool = false
    @State private var showingFrequencySheet: Bool = false
    
    // State for success notification
    @State private var showingSuccessNotification: Bool = false

    // --- Validation Computed Property ---
    private var isFormValid: Bool {
        // 1. Service Name must be chosen (not the default placeholder)
        let isNameSelected = name != "Choose a service"
        // 2. Amount must be greater than zero
        let isAmountValid = amount > 0.0
        
        return isNameSelected && isAmountValid
    }
    
    // --- Helper Function: Reset Form ---
    private func resetForm() {
        name = "Choose a service"
        amount = 0.0
        category = "Subscription"
        startDate = Date()
        frequency = "Weekly"
        isActive = true
    }
    
    // --- Helper Function: Save Action ---
    private func saveSubscription() {
        // Only save if the form is valid (though the button is disabled, this is a safety net)
        if !isFormValid {
            print("Form is invalid. Cannot save.")
            return
        }
        
        // 1. Placeholder for actual save logic (e.g., saving to database)
        print("Saving Subscription: \(name), \(amount), \(category)")
        
        // 2. Show Success Notification
        withAnimation {
            showingSuccessNotification = true
        }
        
        // 3. Reset Form Data
        resetForm()
        
        // 4. Hide notification after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                showingSuccessNotification = false
            }
        }
    }
    
    var body: some View {
        ZStack { // ZStack allows layering the notification on top
            NavigationStack {
                List {
                    // ... Section 1 (Choose Service) remains the same ...
                    Section {
                        Button {
                            showingServiceSheet = true
                        } label: {
                            ChooseServiceView(
                                selectedName: name,
                                selectedPrice: amount == 0.0 ? "$0" : String(format: "$%.2f", amount)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    
                    // ... Section 2 (Details) remains the same ...
                    Section {
                        SubscriptionDetailsView(
                            name: $name,
                            amount: $amount,
                            category: $category,
                            nameTapAction: { showingServiceSheet = true },
                            categoryTapAction: { showingCategorySheet = true }
                        )
                    }
                    
                    // --- Section 3: Schedule ---
                    Section {
                        SubscriptionScheduleView(
                            startDate: $startDate,
                            frequency: $frequency,
                            isActive: $isActive,
                            dateTapAction: {
                                showingDateSheet = true
                            },
                            frequencyTapAction: {
                                showingFrequencySheet = true
                            }
                        )
                    }
                }
                .listStyle(.insetGrouped)
                .navigationTitle("Create Subscription")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(action: { /* Dismiss Parent View */ }) {
                            Image(systemName: "xmark").foregroundColor(.primary)
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        // Action updated to call the save function
                        Button("Save", action: saveSubscription)
                            // --- VALIDATION INTEGRATION ---
                            .disabled(!isFormValid)
                            // ------------------------------
                            .tint(Color("PrimaryBlue"))
                    }
                }
                
                // Service Selection Sheet
                .sheet(isPresented: $showingServiceSheet) {
                    ServiceSelectionView(selectedServiceName: $name) { selectedService in
                        self.name = selectedService.name
                        self.amount = selectedService.monthlyCost
                    }
                    .presentationDetents([.medium, .large])
                }
                
                // Category Selection Sheet
                .sheet(isPresented: $showingCategorySheet) {
                    CategorySelectionView(selectedCategoryName: $category) { selectedName in
                        self.category = selectedName
                    }
                    .presentationDetents([.fraction(0.5), .large])
                }
                
                // Date Selection Sheet
                .sheet(isPresented: $showingDateSheet) {
                    DateSelectionView(selectedDate: $startDate) { newDate in
                        self.startDate = newDate
                    }
                    .presentationDetents([.height(350)])
                }
                
                // Frequency Selection Sheet
                .sheet(isPresented: $showingFrequencySheet) {
                    FrequencySelectionView(selectedFrequency: $frequency) { newFrequency in
                        self.frequency = newFrequency
                    }
                }
            }
            
            // --- Success Notification Overlay ---
            if showingSuccessNotification {
                VStack {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)
                        Text("Subscription Saved!")
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding()
                    .background(Color.green)
                    .cornerRadius(8)
                    .shadow(radius: 10)
                    .padding(.horizontal)
                    
                    Spacer() // Pushes the banner to the top
                }
                // Adds a smooth animation when showing/hiding
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

// --- Custom Subview 1: ChooseServiceView (Visual only) ---
struct ChooseServiceView: View {
    let selectedName: String
    let selectedPrice: String
    
    var body: some View {
        HStack(spacing: 16) {
            let isDefault = selectedName == "Choose a service"
            let iconData = Service.getIcon(for: selectedName)
            
            Image(systemName: isDefault ? "plus" : iconData.icon)
                .font(.title2.weight(.semibold))
                .foregroundColor(isDefault ? .white : iconData.color)
                .frame(width: 44, height: 44)
                .background(isDefault ? Color.blue.opacity(0.8) : .clear)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(selectedName)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(selectedPrice)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// --- Custom Subview 2: SubscriptionDetailsView ---
struct SubscriptionDetailsView: View {
    @Binding var name: String
    @Binding var amount: Double
    @Binding var category: String
    var nameTapAction: () -> Void
    var categoryTapAction: () -> Void
    
    var currentCategory: Category? {
        dummyCategories.first(where: { $0.name == category })
    }
    
    var body: some View {
        Button(action: nameTapAction) {
            HStack {
                Text("Name").foregroundColor(.primary)
                    .padding(.vertical, 8)
                Spacer()
                Text(name).foregroundColor(.gray)
                Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundColor(.gray.opacity(0.7))
            }
        }
        
        HStack {
            Text("Amount")
                .padding(.vertical, 8)
            Spacer()
            Text(amount, format: .currency(code: "USD")).foregroundColor(amount == 0 ? .gray : .primary)
        }
        
        Button(action: categoryTapAction) {
            HStack {
                Text("Category").foregroundColor(.primary)
                    .padding(.vertical, 8)
                Spacer()
                if let cat = currentCategory {
                    Image(systemName: cat.iconName).font(.callout).foregroundColor(cat.iconColor)
                } else {
                    Image(systemName: "questionmark.circle.fill").font(.callout).foregroundColor(.gray)
                }
                Text(category).foregroundColor(.gray)
                Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundColor(.gray.opacity(0.7))
            }
        }
    }
}

// --- Custom Subview 3: SubscriptionScheduleView ---
struct SubscriptionScheduleView: View {
    @Binding var startDate: Date
    @Binding var frequency: String
    @Binding var isActive: Bool
    var dateTapAction: () -> Void
    var frequencyTapAction: () -> Void
    
    var body: some View {
        // Start Date Row
        Button(action: dateTapAction) {
            HStack {
                Text("Start Date").foregroundColor(.primary)
                    .padding(.vertical, 8)
                Spacer()
                HStack {
                    Text(startDate, format: .dateTime.month(.abbreviated).day().year())
                        .foregroundColor(.primary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(6)
            }
        }
        .buttonStyle(.plain)

        // Frequency Row (Now a Button)
        Button(action: frequencyTapAction) {
            HStack {
                Text("Frequency").foregroundColor(.primary)
                    .padding(.vertical, 8)
                Spacer()
                Text(frequency).foregroundColor(.gray)
                Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundColor(.gray.opacity(0.7))
            }
        }
        
        // Active Row
        Toggle("Active", isOn: $isActive)
            .padding(.vertical, 4)
            .tint(Color("PrimaryBlue"))
    }
}

// --- Preview ---
#Preview {
    CreateSubscriptionView()
}
