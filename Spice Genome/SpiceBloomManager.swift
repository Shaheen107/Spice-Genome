

import Foundation
import Combine

class SpiceBloomManager: ObservableObject {
    
    // MARK: - Published List (Auto-Save)
    @Published private(set) var entries: [SpiceBloomEntry] = [] {
        didSet { save() }
    }
    
    // MARK: - Storage Key
    private let storageKey = "SpiceBloomEntries"
    
    // MARK: - Init
    init() {
        load()
    }
    
    // MARK: - CRUD
    func add(_ entry: SpiceBloomEntry) {
        entries.append(entry)
    }
    
    func update(_ updated: SpiceBloomEntry) {
        guard let index = entries.firstIndex(where: { $0.id == updated.id }) else { return }
        entries[index] = updated
    }
    
    func delete(_ indexSet: IndexSet) {
        entries.remove(atOffsets: indexSet)
    }
    
    func deleteEntry(_ entry: SpiceBloomEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries.remove(at: index)
        }
    }
    
    // MARK: - SAVE
    private func save() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    // MARK: - LOAD
    private func load() {
        guard
            let saved = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([SpiceBloomEntry].self, from: saved)
        else {
            loadSampleData()
            return
        }
        
        entries = decoded.isEmpty ? sampleItems() : decoded
    }
    
    // MARK: - SAMPLE DATA
    private func loadSampleData() {
        entries = sampleItems()
    }
    
    private func sampleItems() -> [SpiceBloomEntry] {
        return [
            SpiceBloomEntry(
                spiceName: "Cumin",
                oilType: "Ghee",
                oilSmokePointC: 250,
                bloomTemperatureC: 180,
                bloomDurationSeconds: 30,
                sizzlingSoundIntensity: 8,
                aromaReleasePeakLevel: 9,
                colorInfusionDepthLevel: 7,
                bitternessAppearanceTime: 55,
                splatterRiskLevel: 4,
                oilAbsorptionRatePercent: 22,
                fatSolubilityBehaviorNote: "Releases warm earthy aroma fast",
                foamFormationObservation: false,
                bloomStabilityAfterCooling: "Stable for 6+ minutes",
                heatRampTechniqueUsed: "Slow raise",
                compatibilityWithOtherSpices: "Great with coriander & red chilli",
                bestUseCase: "Tarka for daal & rice dishes",
                servingAromaDistanceMeters: 2.3,
                recommendedHeatRange: "Medium-High",
                createdAt: Date().addingTimeInterval(-3600)
            ),
            
            SpiceBloomEntry(
                spiceName: "Mustard Seeds",
                oilType: "Mustard Oil",
                oilSmokePointC: 220,
                bloomTemperatureC: 200,
                bloomDurationSeconds: 18,
                sizzlingSoundIntensity: 9,
                aromaReleasePeakLevel: 8,
                colorInfusionDepthLevel: 6,
                bitternessAppearanceTime: 25,
                splatterRiskLevel: 7,
                oilAbsorptionRatePercent: 18,
                fatSolubilityBehaviorNote: "Pops quickly, then releases aroma",
                foamFormationObservation: true,
                bloomStabilityAfterCooling: "Drops fast after 3 mins",
                heatRampTechniqueUsed: "Quick heat",
                compatibilityWithOtherSpices: "Perfect with curry leaves & garlic",
                bestUseCase: "South Indian tadka & pickles",
                servingAromaDistanceMeters: 3.1,
                recommendedHeatRange: "High heat short burst",
                createdAt: Date()
            )
        ]
    }
}
