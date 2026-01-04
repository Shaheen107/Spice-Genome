

import Foundation
import Combine

class SpiceShelfManager: ObservableObject {
    
    // MARK: - Published (Auto Save When Changed)
    @Published private(set) var entries: [SpiceShelfEntry] = [] {
        didSet { save() }
    }
    
    // MARK: - Storage Key
    private let storageKey = "SpiceShelfEntries"
    
    // MARK: - Init
    init() {
        load()
    }
    
    // MARK: - CRUD
    func add(_ entry: SpiceShelfEntry) {
        entries.append(entry)
    }
    
    func update(_ updated: SpiceShelfEntry) {
        guard let index = entries.firstIndex(where: { $0.id == updated.id }) else { return }
        entries[index] = updated
    }
    
    func delete(_ indexSet: IndexSet) {
        entries.remove(atOffsets: indexSet)
    }
    
    func deleteEntry(_ entry: SpiceShelfEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries.remove(at: index)
    }
    
    // MARK: - SAVE to UserDefaults
    private func save() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    // MARK: - LOAD from storage
    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([SpiceShelfEntry].self, from: data)
        else {
            loadSampleData()
            return
        }
        
        entries = decoded.isEmpty ? sampleItems() : decoded
    }
    
    // MARK: - Populate Sample Data when empty
    private func loadSampleData() {
        entries = sampleItems()
    }
    
    private func sampleItems() -> [SpiceShelfEntry] {
        return [
            SpiceShelfEntry(
                spiceName: "Turmeric Powder",
                spiceForm: "Powdered",
                packagingType: "Dark Glass Jar",
                lightExposureLevel: 3,
                humidityExposureLevel: 4,
                storageLocationDescription: "Pantry (Dark Shelf)",
                avgRoomTemperatureC: 24.0,
                initialAromaIntensityScore: 9,
                aromaAfter30DaysScore: 8,
                aromaAfter60DaysScore: 7,
                aromaAfter90DaysScore: 6,
                discolorationObserved: false,
                clumpingOrCakingBehavior: "Very mild clumping",
                moldOrPestRiskLevel: 2,
                shelfLifeEstimatedDays: 180,
                potencyRetentionPercent: 85,
                grindingLossIntensityLevel: 3,
                freshnessProtectionMethod: "Silica Gel + Airtight",
                improvementSuggestions: "Regrind small batches to refresh aroma",
                createdAt: Date().addingTimeInterval(-86400 * 15)
            ),
            
            SpiceShelfEntry(
                spiceName: "Black Cardamom",
                spiceForm: "Whole",
                packagingType: "Vacuum Sealed Bag",
                lightExposureLevel: 1,
                humidityExposureLevel: 2,
                storageLocationDescription: "Fridge Compartment",
                avgRoomTemperatureC: 8.0,
                initialAromaIntensityScore: 10,
                aromaAfter30DaysScore: 9,
                aromaAfter60DaysScore: 9,
                aromaAfter90DaysScore: 8,
                discolorationObserved: false,
                clumpingOrCakingBehavior: "None",
                moldOrPestRiskLevel: 1,
                shelfLifeEstimatedDays: 240,
                potencyRetentionPercent: 92,
                grindingLossIntensityLevel: 2,
                freshnessProtectionMethod: "Vacuum + Low Temp",
                improvementSuggestions: "Store small sachets for daily use",
                createdAt: Date()
            )
        ]
    }
}
