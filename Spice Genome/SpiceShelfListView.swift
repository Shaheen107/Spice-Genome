import SwiftUI

struct SpiceShelfListView: View {
    @ObservedObject var manager: SpiceShelfManager
    
    @State private var showAddEdit = false
    @State private var entryToEdit: SpiceShelfEntry? = nil
    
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
                        Image(systemName: "shippingbox.fill")
                            .font(.system(size: 48))
                            .foregroundColor(Color(hex:"#A78BFA"))
                        Text("No storage logs found.\nTap + to store your first spice shelf entry.")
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
                                        ShelfOverviewCard(entry: manager.entries[0])
                                    }
                                    if manager.entries.count > 1 {
                                        ShelfOverviewCard(entry: manager.entries[1])
                                    }
                                }
                                .padding(.horizontal)
                                
                                Text("All Storage Records")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal)
                                    .padding(.top, 12)
                            }
                            
                            // Main Cards
                            LazyVStack(spacing: 12) {
                                ForEach(manager.entries) { entry in
                                    SpiceShelfCard(entry: entry)
                                        .onTapGesture {
                                            entryToEdit = entry
                                            showAddEdit = true
                                        }
                                        .contextMenu {
                                            Button {
                                                entryToEdit = entry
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
            .navigationTitle("Shelf Aroma Ledger")
            .toolbar {
                Button(action: { entryToEdit = nil; showAddEdit = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex:"#A78BFA"))
                }
            }
            .sheet(isPresented: $showAddEdit) {
                SpiceShelfAddEditView(manager: manager, entryToEdit: $entryToEdit)
            }
        }
    }
}

// MARK: - Overview Card
struct ShelfOverviewCard: View {
    let entry: SpiceShelfEntry
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.spiceName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text(entry.spiceForm.capitalized)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 10))
                        Text("\(entry.shelfLifeEstimatedDays)d")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#A78BFA"))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "waveform")
                            .font(.system(size: 10))
                        Text("\(Int(entry.potencyRetentionPercent))%")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#D8B4FE"))
                }
            }
            .padding(12)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex:"#2E1A47"), Color(hex:"#1A0F2E")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex:"#A78BFA").opacity(0.3), lineWidth: 1.2)
        )
    }
}

// MARK: - Main Spice Shelf Card
struct SpiceShelfCard: View {
    let entry: SpiceShelfEntry
    
    var borderColor: Color {
        let colors: [Color] = [
            Color(hex:"#A78BFA"),
            Color(hex:"#D8B4FE"),
            Color(hex:"#E9D5FF"),
            Color(hex:"#C4B5FD"),
            Color(hex:"#B794F6")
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
                        Image(systemName: "shippingbox.fill")
                            .font(.system(size: 10))
                            .foregroundColor(borderColor)
                        Text(entry.spiceForm.capitalized)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Image(systemName: "cube.fill")
                        .font(.system(size: 11))
                    Text(entry.packagingType.prefix(8).capitalized)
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
                // Row 1: Light & Humidity Exposure
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "sun.max.fill",
                        title: "Light",
                        subtitle: "\(entry.lightExposureLevel)/10"
                    )
                    
                    DetailBadge(
                        icon: "water.circle.fill",
                        title: "Humidity",
                        subtitle: "\(entry.humidityExposureLevel)/10"
                    )
                }
                
                // Row 2: Initial & 30 Day Aroma
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "sparkles",
                        title: "Day 1",
                        subtitle: "\(entry.initialAromaIntensityScore)/10"
                    )
                    
                    DetailBadge(
                        icon: "calendar",
                        title: "30d",
                        subtitle: "\(entry.aromaAfter30DaysScore)/10"
                    )
                }
                
                // Row 3: 60 Day & 90 Day Aroma
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "calendar",
                        title: "60d",
                        subtitle: "\(entry.aromaAfter60DaysScore)/10"
                    )
                    
                    DetailBadge(
                        icon: "calendar",
                        title: "90d",
                        subtitle: "\(entry.aromaAfter90DaysScore)/10"
                    )
                }
                
                // Row 4: Shelf Life & Mold Risk
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "hourglass.bottomhalf.fill",
                        title: "Life",
                        subtitle: "\(entry.shelfLifeEstimatedDays)d"
                    )
                    
                    VStack(alignment: .center, spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Mold")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("\(entry.moldOrPestRiskLevel)/10")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(10)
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
