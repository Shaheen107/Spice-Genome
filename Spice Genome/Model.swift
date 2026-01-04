import SwiftUI

// ------------------------------------------------------------
// 1️⃣ Roast & Dry Aroma Activation Ledger
// ------------------------------------------------------------
struct SpiceRoastEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    
    var spiceName: String
    var spiceOriginRegion: String
    var batchHarvestYear: Int
    var roastMethod: String                  // pan, oven, tandoor, sand-roast
    var roastTemperatureC: Double
    var roastDurationSeconds: Int
    var preSoakOrWashUsed: Bool
    var moistureContentBeforeRoastPercent: Double
    var colorShiftDescription: String        // green→tan, brown→deep brown
    var aromaPeakTimeSeconds: Int            // when the aroma peaked
    var aromaSpikeLevel: Int                 // 1–10
    var bitternessDevelopmentLevel: Int      // 1–10
    var burnRiskLevel: Int                   // 1–10
    var postCoolingAromaRetentionLevel: Int  // 1–10
    var grindabilityAfterRoastScore: Int     // 1–10 (easy to grind?)
    var idealUseCaseAfterRoast: String       // rubs, curry base, garam masala
    var storageSuitabilityLevelDays: Int     // how long roast stays potent
    var oilBloomCompatibilityNote: String    // does it bloom well later?
    var roastTechniqueNotes: String
    var createdAt: Date
}

// ------------------------------------------------------------
// 2️⃣ Oil Bloom & Fat Dissolution Ledger (Aroma Release Science)
// ------------------------------------------------------------
struct SpiceBloomEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    
    var spiceName: String
    var oilType: String                      // ghee, butter, coconut, mustard
    var oilSmokePointC: Double               // reference to safety margin
    var bloomTemperatureC: Double
    var bloomDurationSeconds: Int
    var sizzlingSoundIntensity: Int          // 1–10 = volatile compounds release
    var aromaReleasePeakLevel: Int           // 1–10
    var colorInfusionDepthLevel: Int         // 1–10 redness/depth
    var bitternessAppearanceTime: Int        // when it starts to burn
    var splatterRiskLevel: Int               // 1–10
    var oilAbsorptionRatePercent: Double     // spice-to-oil infusion
    var fatSolubilityBehaviorNote: String
    var foamFormationObservation: Bool
    var bloomStabilityAfterCooling: String
    var heatRampTechniqueUsed: String        // quick heat / slow raise
    var compatibilityWithOtherSpices: String
    var bestUseCase: String
    var servingAromaDistanceMeters: Double   // detectable fragrance distance
    var recommendedHeatRange: String
    var createdAt: Date
}

// ------------------------------------------------------------
// 3️⃣ Shelf Aroma Decay & Storage Stability Ledger
// ------------------------------------------------------------
struct SpiceShelfEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    
    var spiceName: String
    var spiceForm: String                    // whole, cracked, powdered
    var packagingType: String                // glass jar, paper pouch, vacuum
    var lightExposureLevel: Int              // 1–10
    var humidityExposureLevel: Int           // 1–10
    var storageLocationDescription: String   // pantry, fridge, sunlit shelf
    var avgRoomTemperatureC: Double
    var initialAromaIntensityScore: Int      // day 1
    var aromaAfter30DaysScore: Int
    var aromaAfter60DaysScore: Int
    var aromaAfter90DaysScore: Int
    var discolorationObserved: Bool
    var clumpingOrCakingBehavior: String
    var moldOrPestRiskLevel: Int             // 1–10
    var shelfLifeEstimatedDays: Int
    var potencyRetentionPercent: Double
    var grindingLossIntensityLevel: Int      // freshness lost after grinding
    var freshnessProtectionMethod: String    // silica gel / vacuum / dark glass
    var improvementSuggestions: String
    var createdAt: Date
}

// ------------------------------------------------------------
// 4️⃣ Pairing Synergy & Food Performance Ledger
// ------------------------------------------------------------
struct SpicePairingEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    
    var spiceName: String
    var companionFoodName: String
    var cuisineStyle: String                 // Mediterranean, Indian, Turkish…
    var applicationForm: String              // whole spice, powder, oil bloom
    var cookingTechnique: String             // fry, braise, smoke, grill
    var synergyFlavorBalanceScore: Int       // 1–10
    var heatToleranceImpact: String          // burns, mellows, sharpens
    var sweetnessContrastCompatibility: Int  // does sweet pair well?
    var acidityHarmonyLevel: Int
    var umamiAmplificationScore: Int
    var bitternessNoticeabilityScore: Int
    var aftertasteDurationSeconds: Int
    var aromaOnPlateDistanceMeters: Double
    var visualColorContrastNote: String
    var customerReactionRating: Int
    var repeatOrderLikelihood: Bool
    var platingMessinessLevel: Int
    var recommendedServingTemperature: String
    var improvementNotes: String
    var createdAt: Date
}


// MARK: - HEX Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

