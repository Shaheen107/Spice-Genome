

import SwiftUI

struct SpicePairingAddEditView: View {
    
    @ObservedObject var manager: SpicePairingManager
    @Binding var entryToEdit: SpicePairingEntry?
    @Environment(\.presentationMode) var presentation
    
    // ******** Dropdown Menus ********
    let styles = ["Indian","Turkish","Mediterranean","Italian"]
    let forms = ["Whole Spice","Powder","Oil Bloom","Crushed"]
    let techniques = ["Fry","Braise","Smoke","Grill"]
    let serveTemp = ["Hot","Warm","Room Temperature","Chilled"]
    
    // ******** Model States ********
    @State private var spiceName = ""
    @State private var companionFoodName = ""
    @State private var cuisineStyle = "Indian"
    @State private var applicationForm = "Whole Spice"
    @State private var cookingTechnique = "Fry"
    @State private var synergyFlavorBalanceScore = ""
    @State private var heatToleranceImpact = ""
    @State private var sweetnessContrastCompatibility = ""
    @State private var acidityHarmonyLevel = ""
    @State private var umamiAmplificationScore = ""
    @State private var bitternessNoticeabilityScore = ""
    @State private var aftertasteDurationSeconds = ""
    @State private var aromaOnPlateDistanceMeters = ""
    @State private var visualColorContrastNote = ""
    @State private var customerReactionRating = ""
    @State private var repeatOrderLikelihood = false
    @State private var platingMessinessLevel = ""
    @State private var recommendedServingTemperature = "Hot"
    @State private var improvementNotes = ""
    
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                
                Section(header:Text("Base Info")){
                    TextField("Spice Name", text:$spiceName)
                    TextField("Companion Food", text:$companionFoodName)
                    
                    Picker("Cuisine Style", selection:$cuisineStyle){
                        ForEach(styles,id:\.self){ Text($0) }
                    }
                }
                
                Section(header:Text("Technique")){
                    Picker("Application Form", selection:$applicationForm){
                        ForEach(forms,id:\.self){ Text($0) }
                    }
                    Picker("Cooking Technique", selection:$cookingTechnique){
                        ForEach(techniques,id:\.self){ Text($0) }
                    }
                }
                
                Section(header:Text("Flavor Metrics")){
                    TextField("Synergy Score (1-10)", text:$synergyFlavorBalanceScore).keyboardType(.numberPad)
                    TextField("Heat Tolerance Impact", text:$heatToleranceImpact)
                    TextField("Sweetness Compatibility", text:$sweetnessContrastCompatibility).keyboardType(.numberPad)
                    TextField("Acidity Harmony", text:$acidityHarmonyLevel).keyboardType(.numberPad)
                    TextField("Umami Score", text:$umamiAmplificationScore).keyboardType(.numberPad)
                    TextField("Bitterness Score", text:$bitternessNoticeabilityScore).keyboardType(.numberPad)
                    TextField("Aftertaste Sec", text:$aftertasteDurationSeconds).keyboardType(.numberPad)
                }
                
                Section(header:Text("Presentation & Aroma")){
                    TextField("Aroma Distance (m)", text:$aromaOnPlateDistanceMeters).keyboardType(.decimalPad)
                    TextField("Color Contrast Note", text:$visualColorContrastNote)
                    
                    TextField("Customer Rating (1-10)", text:$customerReactionRating).keyboardType(.numberPad)
                    Toggle("Repeat Order Likely", isOn:$repeatOrderLikelihood)
                    TextField("Messiness Level (1-10)", text:$platingMessinessLevel).keyboardType(.numberPad)
                    
                    Picker("Serving Temperature", selection:$recommendedServingTemperature){
                        ForEach(serveTemp,id:\.self){ Text($0) }
                    }
                }
                
                Section(header:Text("Improvement Notes")){
                    TextField("Notes", text:$improvementNotes)
                }
            }
            
            .navigationTitle(entryToEdit == nil ? "Add Pairing Log" : "Edit Pairing Log")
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
            .alert("Invalid Fields", isPresented:$showAlert){
                Button("OK",role:.cancel){}
            } message:{Text("Please enter all numeric fields correctly.")}
        }
    }
    
    // ---------------------------- Populate ----------------------------
    func populate(){
        guard let e = entryToEdit else { return }
        
        spiceName=e.spiceName
        companionFoodName=e.companionFoodName
        cuisineStyle=e.cuisineStyle
        applicationForm=e.applicationForm
        cookingTechnique=e.cookingTechnique
        synergyFlavorBalanceScore="\(e.synergyFlavorBalanceScore)"
        heatToleranceImpact=e.heatToleranceImpact
        sweetnessContrastCompatibility="\(e.sweetnessContrastCompatibility)"
        acidityHarmonyLevel="\(e.acidityHarmonyLevel)"
        umamiAmplificationScore="\(e.umamiAmplificationScore)"
        bitternessNoticeabilityScore="\(e.bitternessNoticeabilityScore)"
        aftertasteDurationSeconds="\(e.aftertasteDurationSeconds)"
        aromaOnPlateDistanceMeters="\(e.aromaOnPlateDistanceMeters)"
        visualColorContrastNote=e.visualColorContrastNote
        customerReactionRating="\(e.customerReactionRating)"
        repeatOrderLikelihood=e.repeatOrderLikelihood
        platingMessinessLevel="\(e.platingMessinessLevel)"
        recommendedServingTemperature=e.recommendedServingTemperature
        improvementNotes=e.improvementNotes
    }
    
    // ---------------------------- Save / Update ----------------------------
    func saveData(){
        guard
            let synergy = Int(synergyFlavorBalanceScore),
            let sweet = Int(sweetnessContrastCompatibility),
            let acid = Int(acidityHarmonyLevel),
            let umami = Int(umamiAmplificationScore),
            let bitter = Int(bitternessNoticeabilityScore),
            let aftertaste = Int(aftertasteDurationSeconds),
            let aromaDist = Double(aromaOnPlateDistanceMeters),
            let rating = Int(customerReactionRating),
            let mess = Int(platingMessinessLevel)
        else { showAlert=true; return }
        
        let entry = SpicePairingEntry(
            id: entryToEdit?.id ?? UUID(),
            spiceName: spiceName,
            companionFoodName: companionFoodName,
            cuisineStyle: cuisineStyle,
            applicationForm: applicationForm,
            cookingTechnique: cookingTechnique,
            synergyFlavorBalanceScore: synergy,
            heatToleranceImpact: heatToleranceImpact,
            sweetnessContrastCompatibility: sweet,
            acidityHarmonyLevel: acid,
            umamiAmplificationScore: umami,
            bitternessNoticeabilityScore: bitter,
            aftertasteDurationSeconds: aftertaste,
            aromaOnPlateDistanceMeters: aromaDist,
            visualColorContrastNote: visualColorContrastNote,
            customerReactionRating: rating,
            repeatOrderLikelihood: repeatOrderLikelihood,
            platingMessinessLevel: mess,
            recommendedServingTemperature: recommendedServingTemperature,
            improvementNotes: improvementNotes,
            createdAt: entryToEdit?.createdAt ?? Date()
        )
        
        entryToEdit == nil ? manager.add(entry) : manager.update(entry)
        presentation.wrappedValue.dismiss()
    }
}
