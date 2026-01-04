
import SwiftUI

struct SpiceRoastAddEditView: View {
    
    @ObservedObject var manager: SpiceRoastManager
    @Binding var entryToEdit: SpiceRoastEntry?
    @Environment(\.presentationMode) var presentation
    
    // Dropdowns
    let roastMethods = ["Pan Roast","Oven Roast","Sand Roast","Tandoor Roast"]
    let regions = ["India","Pakistan","Sri Lanka","Turkey","Morocco"]
    let useCases = ["Rubs","Curry Base","Garam Masala","Stew Enhancement"]
    let bloomCompatibility = ["Strong","Moderate","Weak","Uncertain"]
    
    // States (All Model Fields)
    @State private var spiceName = ""
    @State private var spiceOriginRegion = "India"
    @State private var batchHarvestYear = ""
    @State private var roastMethod = "Pan Roast"
    @State private var roastTemperatureC = ""
    @State private var roastDurationSeconds = ""
    @State private var preSoakOrWashUsed = false
    @State private var moistureContentBeforeRoastPercent = ""
    @State private var colorShiftDescription = ""
    @State private var aromaPeakTimeSeconds = ""
    @State private var aromaSpikeLevel = ""
    @State private var bitternessDevelopmentLevel = ""
    @State private var burnRiskLevel = ""
    @State private var postCoolingAromaRetentionLevel = ""
    @State private var grindabilityAfterRoastScore = ""
    @State private var idealUseCaseAfterRoast = "Rubs"
    @State private var storageSuitabilityLevelDays = ""
    @State private var oilBloomCompatibilityNote = "Strong"
    @State private var roastTechniqueNotes = ""
    
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            
            Form {
                
                Section(header: Text("Spice Info")) {
                    TextField("Spice Name", text: $spiceName)
                    Picker("Origin Region", selection: $spiceOriginRegion) {
                        ForEach(regions, id:\.self, content: Text.init)
                    }
                    TextField("Harvest Year", text: $batchHarvestYear).keyboardType(.numberPad)
                }
                
                Section(header: Text("Roast Process")) {
                    Picker("Roast Method", selection: $roastMethod) {
                        ForEach(roastMethods, id:\.self, content: Text.init)
                    }
                    TextField("Temperature °C", text:$roastTemperatureC).keyboardType(.decimalPad)
                    TextField("Duration Seconds", text:$roastDurationSeconds).keyboardType(.numberPad)
                    Toggle("Pre-Soak / Washed", isOn:$preSoakOrWashUsed)
                    TextField("Moisture % Before Roast", text:$moistureContentBeforeRoastPercent).keyboardType(.decimalPad)
                }
                
                Section(header: Text("Aroma & Development")) {
                    TextField("Color Shift Description", text:$colorShiftDescription)
                    TextField("Aroma Peak Time (sec)", text:$aromaPeakTimeSeconds).keyboardType(.numberPad)
                    TextField("Aroma Spike Level (1-10)", text:$aromaSpikeLevel).keyboardType(.numberPad)
                    TextField("Bitterness Level (1-10)", text:$bitternessDevelopmentLevel).keyboardType(.numberPad)
                    TextField("Burn Risk (1-10)", text:$burnRiskLevel).keyboardType(.numberPad)
                }
                
                Section(header: Text("Post Roast Profile")) {
                    TextField("Aroma Retention (1-10)", text:$postCoolingAromaRetentionLevel).keyboardType(.numberPad)
                    TextField("Grindability Score (1-10)", text:$grindabilityAfterRoastScore).keyboardType(.numberPad)
                    Picker("Ideal Use Case", selection:$idealUseCaseAfterRoast) {
                        ForEach(useCases, id:\.self, content: Text.init)
                    }
                    TextField("Storage Days Potent", text:$storageSuitabilityLevelDays).keyboardType(.numberPad)
                    
                    Picker("Oil Bloom Compatibility", selection:$oilBloomCompatibilityNote) {
                        ForEach(bloomCompatibility, id:\.self, content: Text.init)
                    }
                    
                    TextField("Technique Notes", text:$roastTechniqueNotes)
                }
            }
            .navigationTitle(entryToEdit == nil ? "Add Roast Log" : "Edit Roast Log")
            .navigationBarItems(
                leading: Button("Cancel"){ presentation.wrappedValue.dismiss() },
                trailing: Button("Save"){ saveEntry() }
            )
            .onAppear(perform: populate)
            .alert(isPresented:$showAlert) {
                Alert(title:Text("Missing Fields"),
                      message:Text("Please fill all required numeric fields."),
                      dismissButton:.default(Text("OK")))
            }
        }
    }
    
    // ------------------------------------------------------------
    // Load data for editing
    // ------------------------------------------------------------
    private func populate() {
        guard let e = entryToEdit else { return }
        
        spiceName = e.spiceName
        spiceOriginRegion = e.spiceOriginRegion
        batchHarvestYear = "\(e.batchHarvestYear)"
        roastMethod = e.roastMethod
        roastTemperatureC = "\(e.roastTemperatureC)"
        roastDurationSeconds = "\(e.roastDurationSeconds)"
        preSoakOrWashUsed = e.preSoakOrWashUsed
        moistureContentBeforeRoastPercent = "\(e.moistureContentBeforeRoastPercent)"
        colorShiftDescription = e.colorShiftDescription
        aromaPeakTimeSeconds = "\(e.aromaPeakTimeSeconds)"
        aromaSpikeLevel = "\(e.aromaSpikeLevel)"
        bitternessDevelopmentLevel = "\(e.bitternessDevelopmentLevel)"
        burnRiskLevel = "\(e.burnRiskLevel)"
        postCoolingAromaRetentionLevel = "\(e.postCoolingAromaRetentionLevel)"
        grindabilityAfterRoastScore = "\(e.grindabilityAfterRoastScore)"
        idealUseCaseAfterRoast = e.idealUseCaseAfterRoast
        storageSuitabilityLevelDays = "\(e.storageSuitabilityLevelDays)"
        oilBloomCompatibilityNote = e.oilBloomCompatibilityNote
        roastTechniqueNotes = e.roastTechniqueNotes
    }
    
    // ------------------------------------------------------------
    // SAVE Entry (Add or Update)
    // ------------------------------------------------------------
    private func saveEntry() {
        
        guard
            let year = Int(batchHarvestYear),
            let temp = Double(roastTemperatureC),
            let dur = Int(roastDurationSeconds),
            let moist = Double(moistureContentBeforeRoastPercent),
            let peak = Int(aromaPeakTimeSeconds),
            let spike = Int(aromaSpikeLevel),
            let bitter = Int(bitternessDevelopmentLevel),
            let burn = Int(burnRiskLevel),
            let retention = Int(postCoolingAromaRetentionLevel),
            let grind = Int(grindabilityAfterRoastScore),
            let storeDays = Int(storageSuitabilityLevelDays)
        else {
            showAlert = true
            return
        }
        
        let entry = SpiceRoastEntry(
            id: entryToEdit?.id ?? UUID(),
            spiceName: spiceName,
            spiceOriginRegion: spiceOriginRegion,
            batchHarvestYear: year,
            roastMethod: roastMethod,
            roastTemperatureC: temp,
            roastDurationSeconds: dur,
            preSoakOrWashUsed: preSoakOrWashUsed,
            moistureContentBeforeRoastPercent: moist,
            colorShiftDescription: colorShiftDescription,
            aromaPeakTimeSeconds: peak,
            aromaSpikeLevel: spike,
            bitternessDevelopmentLevel: bitter,
            burnRiskLevel: burn,
            postCoolingAromaRetentionLevel: retention,
            grindabilityAfterRoastScore: grind,
            idealUseCaseAfterRoast: idealUseCaseAfterRoast,
            storageSuitabilityLevelDays: storeDays,
            oilBloomCompatibilityNote: oilBloomCompatibilityNote,
            roastTechniqueNotes: roastTechniqueNotes,
            createdAt: entryToEdit?.createdAt ?? Date()
        )
        
        entryToEdit == nil ? manager.add(entry) : manager.update(entry)
        presentation.wrappedValue.dismiss()
    }
}
