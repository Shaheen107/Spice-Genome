

import Foundation
import Combine

class SpiceRoastManager: ObservableObject {
    
    // MARK: - Published List (Auto-Save)
    @Published private(set) var entries: [SpiceRoastEntry] = [] {
        didSet { save() }
    }
    
    // MARK: - Storage Key
    private let storageKey = "SpiceRoastEntries"
    
    // MARK: - Init
    init() {
        load()
    }
    
    // MARK: - CRUD Methods
    func add(_ entry: SpiceRoastEntry) {
        entries.append(entry)
    }
    
    func update(_ updated: SpiceRoastEntry) {
        guard let index = entries.firstIndex(where: { $0.id == updated.id }) else { return }
        entries[index] = updated
    }
    
    func delete(_ indexSet: IndexSet) {
        entries.remove(atOffsets: indexSet)
    }
    
    func deleteEntry(_ entry: SpiceRoastEntry) {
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
            let saved = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([SpiceRoastEntry].self, from: saved)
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
    
    private func sampleItems() -> [SpiceRoastEntry] {
        return [
            SpiceRoastEntry(
                spiceName: "Tellicherry Black Pepper",
                spiceOriginRegion: "Kerala, India",
                batchHarvestYear: 2023,
                roastMethod: "Pan Roast",
                roastTemperatureC: 160,
                roastDurationSeconds: 85,
                preSoakOrWashUsed: false,
                moistureContentBeforeRoastPercent: 12,
                colorShiftDescription: "Dark brown with slight sheen",
                aromaPeakTimeSeconds: 55,
                aromaSpikeLevel: 9,
                bitternessDevelopmentLevel: 3,
                burnRiskLevel: 4,
                postCoolingAromaRetentionLevel: 8,
                grindabilityAfterRoastScore: 9,
                idealUseCaseAfterRoast: "Steak rubs, pepper crusts, soups",
                storageSuitabilityLevelDays: 25,
                oilBloomCompatibilityNote: "Blooms perfectly in ghee",
                roastTechniqueNotes: "Constant tossing prevents scorching",
                createdAt: Date().addingTimeInterval(-86400)
            ),
            
            SpiceRoastEntry(
                spiceName: "Cumin Seeds",
                spiceOriginRegion: "Sindh, Pakistan",
                batchHarvestYear: 2022,
                roastMethod: "Oven Roast",
                roastTemperatureC: 140,
                roastDurationSeconds: 120,
                preSoakOrWashUsed: false,
                moistureContentBeforeRoastPercent: 10,
                colorShiftDescription: "Light brown → aromatic toast",
                aromaPeakTimeSeconds: 70,
                aromaSpikeLevel: 8,
                bitternessDevelopmentLevel: 2,
                burnRiskLevel: 3,
                postCoolingAromaRetentionLevel: 7,
                grindabilityAfterRoastScore: 8,
                idealUseCaseAfterRoast: "Chutneys, pulao, tadka base",
                storageSuitabilityLevelDays: 18,
                oilBloomCompatibilityNote: "Strong bloom in hot oil",
                roastTechniqueNotes: "Best with low-temp slow roast",
                createdAt: Date()
            )
        ]
    }
}
