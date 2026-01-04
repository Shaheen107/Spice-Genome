
import Foundation
import Combine

class SpicePairingManager: ObservableObject {
    
    // MARK: - Published List (Auto Save)
    @Published private(set) var entries: [SpicePairingEntry] = [] {
        didSet { save() }
    }
    
    // MARK: - Storage Key
    private let storageKey = "SpicePairingEntries"
    
    // MARK: - Init
    init() {
        load()
    }
    
    // MARK: - CRUD
    func add(_ entry: SpicePairingEntry) {
        entries.append(entry)
    }
    
    func update(_ updated: SpicePairingEntry) {
        guard let index = entries.firstIndex(where: { $0.id == updated.id }) else { return }
        entries[index] = updated
    }
    
    func delete(_ indexSet: IndexSet) {
        entries.remove(atOffsets: indexSet)
    }
    
    func deleteEntry(_ entry: SpicePairingEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries.remove(at: index)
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
            let data = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([SpicePairingEntry].self, from:data)
        else {
            loadSampleData()
            return
        }
        
        entries = decoded.isEmpty ? sampleItems() : decoded
    }
    
    // MARK: Load 2 Sample Items if Empty
    private func loadSampleData() {
        entries = sampleItems()
    }
    
    private func sampleItems() -> [SpicePairingEntry] {
        return [
            SpicePairingEntry(
                spiceName: "Cumin",
                companionFoodName: "Roasted Lamb",
                cuisineStyle: "Middle Eastern",
                applicationForm: "Powder",
                cookingTechnique: "Grill",
                synergyFlavorBalanceScore: 9,
                heatToleranceImpact: "Mellows heat",
                sweetnessContrastCompatibility: 7,
                acidityHarmonyLevel: 8,
                umamiAmplificationScore: 9,
                bitternessNoticeabilityScore: 3,
                aftertasteDurationSeconds: 45,
                aromaOnPlateDistanceMeters: 2.2,
                visualColorContrastNote: "Golden brown with char marks",
                customerReactionRating: 9,
                repeatOrderLikelihood: true,
                platingMessinessLevel: 3,
                recommendedServingTemperature: "Hot & Fresh",
                improvementNotes: "Add lemon zest for brightness",
                createdAt: Date().addingTimeInterval(-86400 * 3)
            ),
            
            SpicePairingEntry(
                spiceName: "Smoked Paprika",
                companionFoodName: "Creamy Pasta",
                cuisineStyle: "Italian",
                applicationForm: "Oil Bloom",
                cookingTechnique: "Braise",
                synergyFlavorBalanceScore: 8,
                heatToleranceImpact: "Sharpens slightly",
                sweetnessContrastCompatibility: 6,
                acidityHarmonyLevel: 7,
                umamiAmplificationScore: 6,
                bitternessNoticeabilityScore: 2,
                aftertasteDurationSeconds: 30,
                aromaOnPlateDistanceMeters: 1.4,
                visualColorContrastNote: "Bright red flakes over white pasta",
                customerReactionRating: 8,
                repeatOrderLikelihood: true,
                platingMessinessLevel: 4,
                recommendedServingTemperature: "Warm",
                improvementNotes: "Garnish with basil & parmesan",
                createdAt: Date()
            )
        ]
    }
}
