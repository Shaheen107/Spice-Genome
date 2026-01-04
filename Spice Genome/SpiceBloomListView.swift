import SwiftUI

struct SpiceBloomListView: View {
    @ObservedObject var manager: SpiceBloomManager
    
    @State private var showAddEdit = false
    @State private var editEntry: SpiceBloomEntry? = nil
    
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
                        Image(systemName: "drop.fill")
                            .font(.system(size: 48))
                            .foregroundColor(Color(hex:"#FFD93D"))
                        Text("No bloom records found.\nTap + to add your first aroma experiment.")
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
                                        BloomOverviewCard(entry: manager.entries[0])
                                    }
                                    if manager.entries.count > 1 {
                                        BloomOverviewCard(entry: manager.entries[1])
                                    }
                                }
                                .padding(.horizontal)
                                
                                Text("All Blooms")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal)
                                    .padding(.top, 12)
                            }
                            
                            // Main Cards
                            LazyVStack(spacing: 12) {
                                ForEach(manager.entries) { entry in
                                    SpiceBloomCard(entry: entry)
                                        .onTapGesture {
                                            editEntry = entry
                                            showAddEdit = true
                                        }
                                        .contextMenu {
                                            Button {
                                                editEntry = entry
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
            .navigationTitle("Oil Bloom Ledger")
            .toolbar {
                Button(action: { editEntry = nil; showAddEdit = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex:"#FFD93D"))
                }
            }
            .sheet(isPresented: $showAddEdit) {
                SpiceBloomAddEditView(manager: manager, entryToEdit: $editEntry)
            }
        }
    }
}

// MARK: - Overview Card
struct BloomOverviewCard: View {
    let entry: SpiceBloomEntry
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.spiceName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text(entry.oilType)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "thermometer")
                            .font(.system(size: 10))
                        Text("\(Int(entry.bloomTemperatureC))°C")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#FFD93D"))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 10))
                        Text("\(entry.bloomDurationSeconds)s")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(Color(hex:"#F8B739"))
                }
            }
            .padding(12)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex:"#3E3C24"), Color(hex:"#2A2818")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex:"#FFD93D").opacity(0.3), lineWidth: 1.2)
        )
    }
}

// MARK: - Main Spice Bloom Card
struct SpiceBloomCard: View {
    let entry: SpiceBloomEntry
    
    var borderColor: Color {
        let colors: [Color] = [
            Color(hex:"#FFD93D"),
            Color(hex:"#F8B739"),
            Color(hex:"#FF8C42"),
            Color(hex:"#FF6B6B"),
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
                        Image(systemName: "drop.fill")
                            .font(.system(size: 10))
                            .foregroundColor(borderColor)
                        Text(entry.oilType.capitalized)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11))
                    Text("\(Int(entry.bloomTemperatureC))°")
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
                // Row 1: Temperature & Duration
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "thermometer",
                        title: "Bloom",
                        subtitle: "\(Int(entry.bloomTemperatureC))°C"
                    )
                    
                    DetailBadge(
                        icon: "clock.fill",
                        title: "Duration",
                        subtitle: "\(entry.bloomDurationSeconds)s"
                    )
                }
                
                // Row 2: Aroma & Sizzle
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "waveform.circle.fill",
                        title: "Aroma",
                        subtitle: "\(entry.aromaReleasePeakLevel)/10"
                    )
                    
                    DetailBadge(
                        icon: "speaker.wave.2.fill",
                        title: "Sizzle",
                        subtitle: "\(entry.sizzlingSoundIntensity)/10"
                    )
                }
                
                // Row 3: Color & Splatter
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "paintpalette.fill",
                        title: "Color",
                        subtitle: "\(entry.colorInfusionDepthLevel)/10"
                    )
                    
                    DetailBadge(
                        icon: "exclamationmark.circle.fill",
                        title: "Splatter",
                        subtitle: "\(entry.splatterRiskLevel)/10"
                    )
                }
                
                // Row 4: Aroma Distance & Use Case
                HStack(spacing: 12) {
                    DetailBadge(
                        icon: "location.circle.fill",
                        title: "Reach",
                        subtitle: "\(Int(entry.servingAromaDistanceMeters))m"
                    )
                    
                    VStack(alignment: .center, spacing: 4) {
                        Image(systemName: "target")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Use")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(entry.bestUseCase.prefix(10).capitalized)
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
