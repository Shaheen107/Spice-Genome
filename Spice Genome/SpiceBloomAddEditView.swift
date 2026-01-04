import SwiftUI

struct SpiceBloomAddEditView: View {
    
    @ObservedObject var manager: SpiceBloomManager
    @Binding var entryToEdit: SpiceBloomEntry?
    @Environment(\.presentationMode) var presentation
    
    // Dropdown values
    let oils = ["Ghee","Butter","Coconut Oil","Mustard Oil"]
    let heatTechniques = ["Slow Raise","Quick Heat","Ramp Gradual","Pulse Heat"]
    let spicePairs = ["Coriander","Garlic","Chili","Fenugreek"]
    let bestUseCases = ["Tarka","Pickles","Curries","Stews"]
    
    // States matching model
    @State private var spiceName = ""
    @State private var oilType = "Ghee"
    @State private var oilSmokePointC = ""
    @State private var bloomTemperatureC = ""
    @State private var bloomDurationSeconds = ""
    @State private var sizzlingSoundIntensity = ""
    @State private var aromaReleasePeakLevel = ""
    @State private var colorInfusionDepthLevel = ""
    @State private var bitternessAppearanceTime = ""
    @State private var splatterRiskLevel = ""
    @State private var oilAbsorptionRatePercent = ""
    @State private var fatSolubilityBehaviorNote = ""
    @State private var foamFormationObservation = false
    @State private var bloomStabilityAfterCooling = ""
    @State private var heatRampTechniqueUsed = "Slow Raise"
    @State private var compatibilityWithOtherSpices = "Coriander"
    @State private var bestUseCase = "Tarka"
    @State private var servingAromaDistanceMeters = ""
    @State private var recommendedHeatRange = ""
    
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            
            Form {
                //_____________________________
                Section(header: Text("Spice & Oil")) {
                    TextField("Spice Name", text:$spiceName)
                    
                    Picker("Oil Type", selection:$oilType) {
                        ForEach(oils, id:\.self) { item in Text(item) }
                    }
                    
                    TextField("Oil Smoke Point °C", text:$oilSmokePointC)
                        .keyboardType(.decimalPad)
                }
                //_____________________________
                Section(header: Text("Bloom Process")) {
                    TextField("Bloom Temperature °C", text:$bloomTemperatureC)
                        .keyboardType(.decimalPad)
                    
                    TextField("Bloom Duration (s)", text:$bloomDurationSeconds)
                        .keyboardType(.numberPad)
                    
                    TextField("Sizzle Intensity (1-10)", text:$sizzlingSoundIntensity)
                        .keyboardType(.numberPad)
                    
                    TextField("Aroma Peak (1-10)", text:$aromaReleasePeakLevel)
                        .keyboardType(.numberPad)
                }
                //_____________________________
                Section(header: Text("Aroma & Behavior")) {
                    TextField("Color Depth (1-10)", text:$colorInfusionDepthLevel)
                        .keyboardType(.numberPad)
                    
                    TextField("Bitterness Time", text:$bitternessAppearanceTime)
                        .keyboardType(.numberPad)
                    
                    TextField("Splatter Risk (1-10)", text:$splatterRiskLevel)
                        .keyboardType(.numberPad)
                    
                    TextField("Oil Absorption %", text:$oilAbsorptionRatePercent)
                        .keyboardType(.decimalPad)
                    
                    Toggle("Foam Formation Observed", isOn:$foamFormationObservation)
                }
                //_____________________________
                Section(header: Text("After Cooling")) {
                    TextField("Bloom Stability Note", text:$bloomStabilityAfterCooling)
                    TextField("Recommended Heat Range", text:$recommendedHeatRange)
                }
                //_____________________________
                Section(header: Text("Usage & Pairing")) {
                    
                    Picker("Heat Technique", selection:$heatRampTechniqueUsed) {
                        ForEach(heatTechniques, id:\.self) { item in Text(item) }
                    }
                    
                    Picker("Compatibility", selection:$compatibilityWithOtherSpices) {
                        ForEach(spicePairs, id:\.self) { item in Text(item) }
                    }
                    
                    Picker("Best Use", selection:$bestUseCase) {
                        ForEach(bestUseCases, id:\.self) { item in Text(item) }
                    }
                    
                    TextField("Aroma Distance (m)", text:$servingAromaDistanceMeters)
                        .keyboardType(.decimalPad)
                }
                //_____________________________
                Section(header: Text("Notes")) {
                    TextField("Fat Solubility Behavior", text:$fatSolubilityBehaviorNote)
                }
            }
            
            .navigationTitle(entryToEdit == nil ? "Add Bloom Log" : "Edit Bloom Log")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentation.wrappedValue.dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { saveEntry() }
                }
            }
            .onAppear { populate() }
            .alert("Incomplete Fields ⚠️", isPresented:$showAlert) {
                Button("OK", role:.cancel) {}
            } message: {
                Text("Make sure all numeric fields are valid.")
            }
        }
    }
    
    
    // MARK:--------------- Populate on Edit
    func populate() {
        guard let e = entryToEdit else { return }
        
        spiceName = e.spiceName
        oilType = e.oilType
        oilSmokePointC = "\(e.oilSmokePointC)"
        bloomTemperatureC = "\(e.bloomTemperatureC)"
        bloomDurationSeconds = "\(e.bloomDurationSeconds)"
        sizzlingSoundIntensity = "\(e.sizzlingSoundIntensity)"
        aromaReleasePeakLevel = "\(e.aromaReleasePeakLevel)"
        colorInfusionDepthLevel = "\(e.colorInfusionDepthLevel)"
        bitternessAppearanceTime = "\(e.bitternessAppearanceTime)"
        splatterRiskLevel = "\(e.splatterRiskLevel)"
        oilAbsorptionRatePercent = "\(e.oilAbsorptionRatePercent)"
        fatSolubilityBehaviorNote = e.fatSolubilityBehaviorNote
        foamFormationObservation = e.foamFormationObservation
        bloomStabilityAfterCooling = e.bloomStabilityAfterCooling
        heatRampTechniqueUsed = e.heatRampTechniqueUsed
        compatibilityWithOtherSpices = e.compatibilityWithOtherSpices
        bestUseCase = e.bestUseCase
        servingAromaDistanceMeters = "\(e.servingAromaDistanceMeters)"
        recommendedHeatRange = e.recommendedHeatRange
    }
    
    
    // MARK:--------------- Save / Update
    func saveEntry() {
        guard
            let smoke = Double(oilSmokePointC),
            let temp = Double(bloomTemperatureC),
            let dur = Int(bloomDurationSeconds),
            let sizzle = Int(sizzlingSoundIntensity),
            let aroma = Int(aromaReleasePeakLevel),
            let color = Int(colorInfusionDepthLevel),
            let bitter = Int(bitternessAppearanceTime),
            let splatter = Int(splatterRiskLevel),
            let absorb = Double(oilAbsorptionRatePercent),
            let distance = Double(servingAromaDistanceMeters)
        else {
            showAlert = true
            return
        }
        
        let newEntry = SpiceBloomEntry(
            id: entryToEdit?.id ?? UUID(),
            spiceName: spiceName,
            oilType: oilType,
            oilSmokePointC: smoke,
            bloomTemperatureC: temp,
            bloomDurationSeconds: dur,
            sizzlingSoundIntensity: sizzle,
            aromaReleasePeakLevel: aroma,
            colorInfusionDepthLevel: color,
            bitternessAppearanceTime: bitter,
            splatterRiskLevel: splatter,
            oilAbsorptionRatePercent: absorb,
            fatSolubilityBehaviorNote: fatSolubilityBehaviorNote,
            foamFormationObservation: foamFormationObservation,
            bloomStabilityAfterCooling: bloomStabilityAfterCooling,
            heatRampTechniqueUsed: heatRampTechniqueUsed,
            compatibilityWithOtherSpices: compatibilityWithOtherSpices,
            bestUseCase: bestUseCase,
            servingAromaDistanceMeters: distance,
            recommendedHeatRange: recommendedHeatRange,
            createdAt: entryToEdit?.createdAt ?? Date()
        )
        
        entryToEdit == nil ? manager.add(newEntry) : manager.update(newEntry)
        presentation.wrappedValue.dismiss()
    }
}
