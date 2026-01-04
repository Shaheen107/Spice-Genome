import SwiftUI


// MARK: - Analysis Dashboard View
struct AnalysisDashboardView: View {
    @ObservedObject var roast: SpiceRoastManager
    @ObservedObject var bloom: SpiceBloomManager
    @ObservedObject var shelf: SpiceShelfManager
    @ObservedObject var pairing: SpicePairingManager
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex:"#0A0E12"), Color(hex:"#1A1F2E")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Spice Lab Analytics")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Comprehensive insights across all your spice experiments")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 16)
                        
                        // Summary Cards
                        VStack(spacing: 12) {
                            SummaryCard(
                                title: "Total Roasts",
                                count: roast.entries.count,
                                icon: "flame.fill",
                                color: Color(hex:"#FF6B6B")
                            )
                            
                            SummaryCard(
                                title: "Oil Blooms",
                                count: bloom.entries.count,
                                icon: "drop.fill",
                                color: Color(hex:"#FFD93D")
                            )
                            
                            SummaryCard(
                                title: "Storage Logs",
                                count: shelf.entries.count,
                                icon: "shippingbox.fill",
                                color: Color(hex:"#A78BFA")
                            )
                            
                            SummaryCard(
                                title: "Pairings",
                                count: pairing.entries.count,
                                icon: "fork.knife",
                                color: Color(hex:"#FF9F1C")
                            )
                        }
                        .padding(.horizontal)
                        
                        // Statistics Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Statistics")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal)
                            
                            if roast.entries.count > 0 {
                                StatisticsCard(
                                    title: "Roasting",
                                    icon: "flame.fill",
                                    stats: [
                                        ("Avg Temp", "\(Int(roast.entries.map { $0.roastTemperatureC }.reduce(0, +) / Double(roast.entries.count)))°C"),
                                        ("Avg Duration", "\(roast.entries.map { $0.roastDurationSeconds }.reduce(0, +) / roast.entries.count)s"),
                                        ("Avg Aroma", "\(roast.entries.map { $0.aromaSpikeLevel }.reduce(0, +) / roast.entries.count)/10")
                                    ],
                                    color: Color(hex:"#FF6B6B")
                                )
                            }
                            
                            if bloom.entries.count > 0 {
                                StatisticsCard(
                                    title: "Oil Blooming",
                                    icon: "drop.fill",
                                    stats: [
                                        ("Avg Bloom", "\(Int(bloom.entries.map { $0.bloomTemperatureC }.reduce(0, +) / Double(bloom.entries.count)))°C"),
                                        ("Avg Duration", "\(bloom.entries.map { $0.bloomDurationSeconds }.reduce(0, +) / bloom.entries.count)s"),
                                        ("Avg Aroma", "\(bloom.entries.map { $0.aromaReleasePeakLevel }.reduce(0, +) / bloom.entries.count)/10")
                                    ],
                                    color: Color(hex:"#FFD93D")
                                )
                            }
                            
                            if shelf.entries.count > 0 {
                                StatisticsCard(
                                    title: "Storage",
                                    icon: "shippingbox.fill",
                                    stats: [
                                        ("Avg Shelf Life", "\(shelf.entries.map { $0.shelfLifeEstimatedDays }.reduce(0, +) / shelf.entries.count)d"),
                                        ("Avg Retention", "\(Int(shelf.entries.map { $0.potencyRetentionPercent }.reduce(0, +) / Double(shelf.entries.count)))%"),
                                        ("Avg Mold Risk", "\(shelf.entries.map { $0.moldOrPestRiskLevel }.reduce(0, +) / shelf.entries.count)/10")
                                    ],
                                    color: Color(hex:"#A78BFA")
                                )
                            }
                            
                            if pairing.entries.count > 0 {
                                StatisticsCard(
                                    title: "Pairings",
                                    icon: "fork.knife",
                                    stats: [
                                        ("Avg Rating", "\(pairing.entries.map { $0.customerReactionRating }.reduce(0, +) / pairing.entries.count)/10"),
                                        ("Avg Synergy", "\(pairing.entries.map { $0.synergyFlavorBalanceScore }.reduce(0, +) / pairing.entries.count)/10"),
                                        ("Avg Umami", "\(pairing.entries.map { $0.umamiAmplificationScore }.reduce(0, +) / pairing.entries.count)/10")
                                    ],
                                    color: Color(hex:"#FF9F1C")
                                )
                            }
                        }
                        .padding(.horizontal)
                        
                        // Empty State
                        if roast.entries.isEmpty && bloom.entries.isEmpty &&
                           shelf.entries.isEmpty && pairing.entries.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "chart.bar.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(.white.opacity(0.3))
                                
                                Text("No Data Yet")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.6))
                                
                                Text("Start adding entries to see analytics here")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                            .padding(.vertical, 40)
                        }
                        
                        Spacer(minLength: 20)
                    }
                }
            }
           // .navigationTitle("Analysis")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Summary Card
struct SummaryCard: View {
    let title: String
    let count: Int
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
                
                Text("\(count)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(color)
                .padding(16)
                .background(color.opacity(0.15))
                .cornerRadius(12)
        }
        .padding(16)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex:"#16202A"), Color(hex:"#0D131A")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: color.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Statistics Card
struct StatisticsCard: View {
    let title: String
    let icon: String
    let stats: [(String, String)]
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(stats, id: \.0) { label, value in
                    HStack {
                        Text(label)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Spacer()
                        
                        Text(value)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(color)
                    }
                }
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(hex:"#16202A"), Color(hex:"#0D131A")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}
