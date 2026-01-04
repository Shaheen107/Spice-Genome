

import SwiftUI

struct SpiceShelfAddEditView: View {
    
    @ObservedObject var manager: SpiceShelfManager
    @Binding var entryToEdit: SpiceShelfEntry?
    @Environment(\.presentationMode) var presentation
    
    // PICKERS
    let forms = ["Whole","Cracked","Powdered"]
    let packages = ["Glass Jar","Dark Glass","Paper Pouch","Vacuum","Tin Box"]
    let protectMethods = ["Silica Gel","Vacuum Seal","Dark Glass","Airtight Bag"]
    
    // STATES (exact model)
    @State private var spiceName = ""
    @State private var spiceForm = "Whole"
    @State private var packagingType = "Glass Jar"
    @State private var lightExposureLevel = ""
    @State private var humidityExposureLevel = ""
    @State private var storageLocationDescription = ""
    @State private var avgRoomTemperatureC = ""
    @State private var initialAromaIntensityScore = ""
    @State private var aromaAfter30DaysScore = ""
    @State private var aromaAfter60DaysScore = ""
    @State private var aromaAfter90DaysScore = ""
    @State private var discolorationObserved = false
    @State private var clumpingOrCakingBehavior = ""
    @State private var moldOrPestRiskLevel = ""
    @State private var shelfLifeEstimatedDays = ""
    @State private var potencyRetentionPercent = ""
    @State private var grindingLossIntensityLevel = ""
    @State private var freshnessProtectionMethod = "Silica Gel"
    @State private var improvementSuggestions = ""
    
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                
                Section(header: Text("Spice Info")) {
                    TextField("Spice Name", text:$spiceName)
                    
                    Picker("Spice Form", selection:$spiceForm) {
                        ForEach(forms,id:\.self){ Text($0) }
                    }
                    
                    Picker("Packaging", selection:$packagingType) {
                        ForEach(packages,id:\.self){ Text($0) }
                    }
                }
                
                Section(header: Text("Environment")) {
                    TextField("Light Exposure (1-10)", text:$lightExposureLevel).keyboardType(.numberPad)
                    TextField("Humidity Level (1-10)", text:$humidityExposureLevel).keyboardType(.numberPad)
                    TextField("Storage Location", text:$storageLocationDescription)
                    TextField("Avg Temp °C", text:$avgRoomTemperatureC).keyboardType(.decimalPad)
                }
                
                Section(header: Text("Aroma Tracking")) {
                    TextField("Initial Aroma Score", text:$initialAromaIntensityScore).keyboardType(.numberPad)
                    TextField("Aroma After 30 Days", text:$aromaAfter30DaysScore).keyboardType(.numberPad)
                    TextField("Aroma After 60 Days", text:$aromaAfter60DaysScore).keyboardType(.numberPad)
                    TextField("Aroma After 90 Days", text:$aromaAfter90DaysScore).keyboardType(.numberPad)
                    Toggle("Discoloration Observed", isOn:$discolorationObserved)
                    TextField("Clumping Behavior", text:$clumpingOrCakingBehavior)
                }
                
                Section(header: Text("Risks & Shelf Life")) {
                    TextField("Mold Risk (1-10)", text:$moldOrPestRiskLevel).keyboardType(.numberPad)
                    TextField("Estimated Shelf Life (days)", text:$shelfLifeEstimatedDays).keyboardType(.numberPad)
                    TextField("Potency Retention %", text:$potencyRetentionPercent).keyboardType(.decimalPad)
                    TextField("Grinding Loss Level", text:$grindingLossIntensityLevel).keyboardType(.numberPad)
                    
                    Picker("Freshness Protection", selection:$freshnessProtectionMethod) {
                        ForEach(protectMethods,id:\.self){ Text($0) }
                    }
                }
                
                Section(header: Text("Notes & Improvements")) {
                    TextField("Suggestions", text:$improvementSuggestions)
                }
            }
            
            .navigationTitle(entryToEdit == nil ? "Add Shelf Record" : "Edit Shelf Record")
            .toolbar {
                ToolbarItem(placement:.navigationBarLeading){
                    Button("Cancel"){ presentation.wrappedValue.dismiss() }
                }
                
                ToolbarItem(placement:.navigationBarTrailing){
                    Button("Save"){ saveData() }
                        .font(.headline)
                }
            }
            .onAppear{ populate() }
            .alert("Missing Fields", isPresented:$showAlert){ Button("OK",role:.cancel){} }
        }
    }
    
    
    // MARK: Populate on Edit
    func populate(){
        guard let e = entryToEdit else { return }
        
        spiceName=e.spiceName
        spiceForm=e.spiceForm
        packagingType=e.packagingType
        lightExposureLevel="\(e.lightExposureLevel)"
        humidityExposureLevel="\(e.humidityExposureLevel)"
        storageLocationDescription=e.storageLocationDescription
        avgRoomTemperatureC="\(e.avgRoomTemperatureC)"
        initialAromaIntensityScore="\(e.initialAromaIntensityScore)"
        aromaAfter30DaysScore="\(e.aromaAfter30DaysScore)"
        aromaAfter60DaysScore="\(e.aromaAfter60DaysScore)"
        aromaAfter90DaysScore="\(e.aromaAfter90DaysScore)"
        discolorationObserved=e.discolorationObserved
        clumpingOrCakingBehavior=e.clumpingOrCakingBehavior
        moldOrPestRiskLevel="\(e.moldOrPestRiskLevel)"
        shelfLifeEstimatedDays="\(e.shelfLifeEstimatedDays)"
        potencyRetentionPercent="\(e.potencyRetentionPercent)"
        grindingLossIntensityLevel="\(e.grindingLossIntensityLevel)"
        freshnessProtectionMethod=e.freshnessProtectionMethod
        improvementSuggestions=e.improvementSuggestions
    }
    
    
    // MARK: Save & Update
    func saveData(){
        guard
            let light = Int(lightExposureLevel),
            let humid = Int(humidityExposureLevel),
            let temp = Double(avgRoomTemperatureC),
            let score0 = Int(initialAromaIntensityScore),
            let score30 = Int(aromaAfter30DaysScore),
            let score60 = Int(aromaAfter60DaysScore),
            let score90 = Int(aromaAfter90DaysScore),
            let mold = Int(moldOrPestRiskLevel),
            let shelf = Int(shelfLifeEstimatedDays),
            let retain = Double(potencyRetentionPercent),
            let grindLoss = Int(grindingLossIntensityLevel)
        else { showAlert = true; return }
        
        let newEntry = SpiceShelfEntry(
            id: entryToEdit?.id ?? UUID(),
            spiceName: spiceName,
            spiceForm: spiceForm,
            packagingType: packagingType,
            lightExposureLevel: light,
            humidityExposureLevel: humid,
            storageLocationDescription: storageLocationDescription,
            avgRoomTemperatureC: temp,
            initialAromaIntensityScore: score0,
            aromaAfter30DaysScore: score30,
            aromaAfter60DaysScore: score60,
            aromaAfter90DaysScore: score90,
            discolorationObserved: discolorationObserved,
            clumpingOrCakingBehavior: clumpingOrCakingBehavior,
            moldOrPestRiskLevel: mold,
            shelfLifeEstimatedDays: shelf,
            potencyRetentionPercent: retain,
            grindingLossIntensityLevel: grindLoss,
            freshnessProtectionMethod: freshnessProtectionMethod,
            improvementSuggestions: improvementSuggestions,
            createdAt: entryToEdit?.createdAt ?? Date()
        )
        
        entryToEdit == nil ? manager.add(newEntry) : manager.update(newEntry)
        presentation.wrappedValue.dismiss()
    }
}
