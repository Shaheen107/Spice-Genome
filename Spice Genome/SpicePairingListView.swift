import SwiftUI

struct SpicePairingListView: View {
    @ObservedObject var manager: SpicePairingManager
    
    @State private var showAddEdit = false
    @State private var selectedEntry: SpicePairingEntry? = nil
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex:"#0A0E12"), Color(hex:"#1A1F2E")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ).ignoresSafeArea()
                
                if manager.entries.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "fork.knife.circle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(Color(hex:"#FF9F1C"))
                        Text("No Pairing Logs Yet.\nTap + to add a new synergy experiment.")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            // Overview Cards Section
                            if manager.entries.count >= 1 {
                                Text("Overview")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal)
                                    .padding(.top, 8)
                                
                                VStack(spacing: 12) {
                                    if manager.entries.count > 0 {
                                        PairingOverviewCard(entry: manager.entries[0])
                                    }
                                    if manager.entries.count > 1 {
                                        PairingOverviewCard(entry: manager.entries[1])
                                    }
                                }
                                .padding(.horizontal)
                                
                                Text("All Pairings")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal)
                                    .padding(.top, 12)
                            }
                            
                            // Main Cards
                            LazyVStack(spacing: 12) {
                                ForEach(manager.entries) { entry in
                                    SpicePairingCard(entry: entry)
                                        .onTapGesture {
                                            selectedEntry = entry
                                            showAddEdit = true
                                        }
                                        .contextMenu {
                                            Button {
                                                selectedEntry = entry
                                                showAddEdit = true
                                            } label: {
                                                Label("Edit Entry", systemImage: "pencil")
                                            }
                                            
                                            Button(role: .destructive) {
                                                manager.deleteEntry(entry)
                                            } label: {
                                                Label("Delete Entry", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationTitle("Pairing Synergy Lab")
            .toolbar {
                Button(action: { selectedEntry = nil; showAddEdit = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex:"#FF9F1C"))
                }
            }
            .sheet(isPresented: $showAddEdit) {
                SpicePairingAddEditView(manager: manager, entryToEdit: $selectedEntry)
            }
        }
    }
}

// MARK: - Overview Card
struct PairingOverviewCard: View {
    let entry: SpicePairingEntry
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.spiceName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text(entry.companionFoodName)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 10))
                        Text(entry.cuisineStyle.prefix(8).capitalized)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#FF9F1C"))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                        Text("\(entry.customerReactionRating)/10")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#FFB84D"))
                }
            }
            .padding(12)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex:"#4A3A1A"), Color(hex:"#2D2414")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex:"#FF9F1C").opacity(0.3), lineWidth: 1.2)
        )
    }
}

// MARK: - Main Spice Pairing Card
struct SpicePairingCard: View {
    let entry: SpicePairingEntry
    
    var borderColor: Color {
        let colors: [Color] = [
            Color(hex:"#FF9F1C"),
            Color(hex:"#FFB84D"),
            Color(hex:"#FFC947"),
            Color(hex:"#FFDA55"),
            Color(hex:"#FFA500")
        ]
        let hashValue = abs(entry.id.hashValue)
        return colors[hashValue % colors.count]
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header Section
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.spiceName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "fork.knife.circle.fill")
                            .font(.system(size: 10))
                            .foregroundColor(borderColor)
                        Text(entry.companionFoodName.prefix(15).capitalized)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Image(systemName: "globe.americas.fill")
                        .font(.system(size: 11))
                    Text(entry.cuisineStyle.prefix(8).capitalized)
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundColor(.white.opacity(0.7))
            }
            .padding(14)
            .background(Color.black.opacity(0.2))
            
            // Divider
            Divider()
                .background(borderColor.opacity(0.3))
            
            // Details Grid Section
            VStack(alignment: .leading, spacing: 10) {
                // Row 1: Application Form & Cooking Technique
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "sparkles",
                        title: "Form",
                        subtitle: entry.applicationForm.prefix(9).capitalized
                    )
                    
                    DetailBadge(
                        icon: "flame.fill",
                        title: "Technique",
                        subtitle: entry.cookingTechnique.prefix(7).capitalized
                    )
                }
                
                // Row 2: Flavor Balance & Umami
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "waveform.circle.fill",
                        title: "Synergy",
                        subtitle: "\(entry.synergyFlavorBalanceScore)/10"
                    )
                    
                    DetailBadge(
                        icon: "circle.fill",
                        title: "Umami",
                        subtitle: "\(entry.umamiAmplificationScore)/10"
                    )
                }
                
                // Row 3: Sweetness & Acidity
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "drop.fill",
                        title: "Sweet",
                        subtitle: "\(entry.sweetnessContrastCompatibility)/10"
                    )
                    
                    DetailBadge(
                        icon: "drop.triangle.fill",
                        title: "Acidity",
                        subtitle: "\(entry.acidityHarmonyLevel)/10"
                    )
                }
                
                // Row 4: Customer Rating & Aroma Distance
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "star.fill",
                        title: "Rating",
                        subtitle: "\(entry.customerReactionRating)/10"
                    )
                    
                    DetailBadge(
                        icon: "location.circle.fill",
                        title: "Aroma",
                        subtitle: "\(Int(entry.aromaOnPlateDistanceMeters))m"
                    )
                }

            }
            .padding(14)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex:"#16202A"), Color(hex:"#0D131A")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(borderColor.opacity(0.4), lineWidth: 1.5)
        )
        .shadow(color: borderColor.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}
