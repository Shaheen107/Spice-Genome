import SwiftUI

struct MainTabView: View {
    
    // Create managers ONCE (shared for entire app)
    @StateObject private var roastManager = SpiceRoastManager()
    @StateObject private var bloomManager = SpiceBloomManager()
    @StateObject private var shelfManager = SpiceShelfManager()
    @StateObject private var pairingManager = SpicePairingManager()
    
    var body: some View {
        TabView {
            
            // 1️⃣ Roasting Lab
            SpiceRoastListView(manager: roastManager)
                .tabItem {
                    Image(systemName: "flame.fill")
                    Text("Roast")
                }
            
            // 2️⃣ Oil Bloom & Aroma Ledger
            SpiceBloomListView(manager: bloomManager)
                .tabItem {
                    Image(systemName: "drop.fill")
                    Text("Bloom")
                }
            
            // 3️⃣ Shelf Storage & Aroma Decay Ledger
            SpiceShelfListView(manager: shelfManager)
                .tabItem {
                    Image(systemName: "shippingbox.fill")
                    Text("Shelf")
                }
            
            // 4️⃣ Pairing Synergy & Food Ledger
            SpicePairingListView(manager: pairingManager)
                .tabItem {
                    Image(systemName: "fork.knife")
                    Text("Pairing")
                }
            
            AnalysisDashboardView(
                roast: roastManager,
                bloom: bloomManager,
                shelf: shelfManager,
                pairing: pairingManager
            )
            .tabItem {
                Image(systemName:"chart.bar.doc.horizontal.fill")
                Text("Analysis")
            }

        }
        .accentColor(Color(hex:"#F6C744"))   // tab highlight color
        .preferredColorScheme(.dark)         // keep theme consistent
    }
}
