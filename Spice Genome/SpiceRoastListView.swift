import SwiftUI

struct SpiceRoastListView: View {
    @ObservedObject var manager: SpiceRoastManager
    
    @State private var showAddSheet = false
    @State private var selectedEntry: SpiceRoastEntry? = nil
    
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
                        Image(systemName: "sparkles")
                            .font(.system(size: 48))
                            .foregroundColor(Color(hex:"#FF6B6B"))
                        Text("No roast logs yet.\nTap + to add your first spice roast record.")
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
                                        OverviewCard(entry: manager.entries[0])
                                    }
                                    if manager.entries.count > 1 {
                                        OverviewCard(entry: manager.entries[1])
                                    }
                                }
                                .padding(.horizontal)
                                
                                Text("All Roasts")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal)
                                    .padding(.top, 12)
                            }
                            
                            // Main Cards
                            LazyVStack(spacing: 12) {
                                ForEach(manager.entries) { entry in
                                    SpiceRoastCard(entry: entry)
                                        .onTapGesture {
                                            selectedEntry = entry
                                            showAddSheet = true
                                        }
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                manager.deleteEntry(entry)
                                            } label: {
                                                Label("Delete Entry", systemImage: "trash")
                                            }
                                            
                                            Button {
                                                selectedEntry = entry
                                                showAddSheet = true
                                            } label: {
                                                Label("Edit Entry", systemImage: "pencil")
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
            .navigationTitle("Spice Roasting Lab")
            .toolbar {
                Button(action: { selectedEntry = nil; showAddSheet = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex:"#FF6B6B"))
                }
            }
            .sheet(isPresented: $showAddSheet) {
                SpiceRoastAddEditView(manager: manager, entryToEdit: $selectedEntry)
            }
        }
    }
}

// MARK: - Overview Card
struct OverviewCard: View {
    let entry: SpiceRoastEntry
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.spiceName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text(entry.spiceOriginRegion)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "thermometer")
                            .font(.system(size: 10))
                        Text("\(Int(entry.roastTemperatureC))°C")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#4ECDC4"))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                        Text("\(entry.roastDurationSeconds)s")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#95E1D3"))
                }
            }
            .padding(12)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex:"#1E3C40"), Color(hex:"#0F2022")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex:"#4ECDC4").opacity(0.3), lineWidth: 1.2)
        )
    }
}

// MARK: - Main Spice Roast Card
struct SpiceRoastCard: View {
    let entry: SpiceRoastEntry
    
    var borderColor: Color {
        let colors: [Color] = [
            Color(hex:"#FF6B6B"),
            Color(hex:"#4ECDC4"),
            Color(hex:"#FFE66D"),
            Color(hex:"#95E1D3"),
            Color(hex:"#FF8B94")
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
                        Image(systemName: "location.fill")
                            .font(.system(size: 10))
                            .foregroundColor(borderColor)
                        Text(entry.spiceOriginRegion)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 11))
                    Text("\(entry.batchHarvestYear)")
                        .font(.system(size: 12, weight: .semibold))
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
                // Row 1: Roast Method & Temperature
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "flame.fill",
                        title: "Roast",
                        subtitle: entry.roastMethod.prefix(8).capitalized
                    )
                    
                    DetailBadge(
                        icon: "thermometer",
                        title: "Temp",
                        subtitle: "\(Int(entry.roastTemperatureC))°"
                    )
                }
                
                // Row 2: Duration & Aroma
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "clock.fill",
                        title: "Duration",
                        subtitle: "\(entry.roastDurationSeconds)s"
                    )
                    
                    DetailBadge(
                        icon: "nose.circle.fill",
                        title: "Aroma",
                        subtitle: "\(entry.aromaSpikeLevel)/10"
                    )
                }
                
                // Row 3: Bitterness & Storage
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "square.fill",
                        title: "Bitter",
                        subtitle: "\(entry.bitternessDevelopmentLevel)/10"
                    )
                    
                    DetailBadge(
                        icon: "cube.fill",
                        title: "Storage",
                        subtitle: "\(entry.storageSuitabilityLevelDays)d"
                    )
                }
                
                // Row 4: Burn Risk
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "exclamationmark.circle.fill",
                        title: "Burn Risk",
                        subtitle: "\(entry.burnRiskLevel)/10"
                    )
                    
                    VStack(alignment: .center, spacing: 4) {
                        Image(systemName: "target")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Use")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(entry.idealUseCaseAfterRoast.prefix(10).capitalized)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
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

// MARK: - Detail Badge Component
struct DetailBadge: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
            
            Text(subtitle)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(Color.white.opacity(0.05))
        .cornerRadius(10)
    }
}
