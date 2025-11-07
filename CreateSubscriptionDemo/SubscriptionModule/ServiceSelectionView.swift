//
//  ServiceSelectionView.swift
//  CreateSubscriptionDemo
//
//  Created by Jay Jariwala on 07/11/25.
//

import SwiftUI

// --- 1. Data Model ---
struct Service: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let monthlyCost: Double
    let iconName: String
    let iconColor: Color
    
    // Static helper to map service names to dummy icons/colors
    static func getIcon(for name: String) -> (icon: String, color: Color) {
        switch name {
        case "Netflix": return ("n.circle.fill", .red)
        case "Hulu": return ("h.circle.fill", .green)
        case "Spotify": return ("s.circle.fill", .green)
        case "PlayStation+": return ("gamecontroller.fill", .blue)
        case "Paramount+": return ("p.circle.fill", .blue.opacity(0.8))
        case "YouTube Music": return ("y.circle.fill", .red)
        case "Amazon Prime": return ("a.circle.fill", .blue)
        case "Disney+": return ("d.circle.fill", .purple)
        default: return ("plus", .blue) // Default for "Choose a service"
        }
    }
}

// Dummy data
let dummyServices: [Service] = [
    Service(name: "Netflix", monthlyCost: 15.99, iconName: Service.getIcon(for: "Netflix").icon, iconColor: Service.getIcon(for: "Netflix").color),
    Service(name: "Hulu", monthlyCost: 7.99, iconName: Service.getIcon(for: "Hulu").icon, iconColor: Service.getIcon(for: "Hulu").color),
    Service(name: "Spotify", monthlyCost: 10.99, iconName: Service.getIcon(for: "Spotify").icon, iconColor: Service.getIcon(for: "Spotify").color),
    Service(name: "PlayStation+", monthlyCost: 9.99, iconName: Service.getIcon(for: "PlayStation+").icon, iconColor: Service.getIcon(for: "PlayStation+").color),
    Service(name: "Paramount+", monthlyCost: 5.99, iconName: Service.getIcon(for: "Paramount+").icon, iconColor: Service.getIcon(for: "Paramount+").color),
    Service(name: "YouTube Music", monthlyCost: 11.99, iconName: Service.getIcon(for: "YouTube Music").icon, iconColor: Service.getIcon(for: "YouTube Music").color),
    Service(name: "Amazon Prime", monthlyCost: 14.99, iconName: Service.getIcon(for: "Amazon Prime").icon, iconColor: Service.getIcon(for: "Amazon Prime").color),
    Service(name: "Disney+", monthlyCost: 7.99, iconName: Service.getIcon(for: "Disney+").icon, iconColor: Service.getIcon(for: "Disney+").color)
]

// --- 2. Custom View: ServiceCell ---
struct ServiceCell: View {
    let service: Service
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: service.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .foregroundColor(service.iconColor)
            
            Text(service.name)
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
struct ServiceSelectionView: View {
    @State private var searchText: String = ""
    @Environment(\.dismiss) var dismiss
    
    // Binding to the parent's currently selected name (for initial state)
    @Binding var selectedServiceName: String
    
    // Local state to track selection before confirmation
    @State private var tempSelectedName: String
    
    // Callback function to send data back to the parent
    var onSelectService: (Service) -> Void
    
    // Custom initializer to initialize the local state from the binding
    init(selectedServiceName: Binding<String>, onSelectService: @escaping (Service) -> Void) {
        self._selectedServiceName = selectedServiceName
        self.onSelectService = onSelectService
        // Initialize local state with the current bound value
        self._tempSelectedName = State(initialValue: selectedServiceName.wrappedValue)
    }

    var filteredServices: [Service] {
        if searchText.isEmpty {
            return dummyServices
        } else {
            return dummyServices.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredServices) { service in
                    // FIX: Using the simpler Button initializer (action: {})
                    Button(action: {
                        // 1. Only update the local temporary state on tap
                        tempSelectedName = service.name
                        // Do NOT dismiss or call the parent callback yet
                    }) {
                        ServiceCell(
                            service: service,
                            // Check if this service's name matches the TEMP state
                            isSelected: service.name == tempSelectedName
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .listStyle(.plain)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always))
            .navigationTitle("Services")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        // 1. Find the selected service object based on the final name
                        if let selectedService = dummyServices.first(where: { $0.name == tempSelectedName }) {
                            // 2. Call the closure to update the parent view
                            onSelectService(selectedService)
                        }
                        
                        // 3. Dismiss the sheet
                        dismiss()
                    }
                    .tint(Color("PrimaryBlue"))
                }
            }
        }
        .padding(.top)
    }
}

// --- Preview ---
#Preview {
    // We mock the binding and the closure for the preview
    ServiceSelectionView(selectedServiceName: .constant("Netflix")) { selectedService in
        print("Selected (on Done): \(selectedService.name)")
    }
}
