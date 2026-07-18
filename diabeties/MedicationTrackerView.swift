// FILE: MedicationTrackerView.swift (FIXED ALL WARNINGS)
// PURPOSE: ASTHMA MEDICATION TRACKER - Track inhalers, doses, and refills
// FIXED: All immutable property and Codable warnings

import SwiftUI

struct MedicationTrackerView: View {
    let selectedMode: HealthMode
    let userName: String
    let selectedTriggers: [AsthmaTrigger]
    @ObservedObject var router: AppRouter
    
    @AppStorage("asthma_medications_v1") private var storedMedicationsData: String = ""
    @State private var medications: [AsthmamedicalMedication] = []
    @State private var showAddMed: Bool = false
    @State private var selectedMedication: AsthmamedicalMedication? = nil
    @State private var showMedicationDetail: Bool = false
    
    private var sortedMedications: [AsthmamedicalMedication] {
        medications.sorted { $0.refillDate < $1.refillDate }
    }
    
    private var upcomingRefillText: String {
        guard let next = sortedMedications.first else { return "No refill set" }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: next.refillDate).day ?? 0
        if days < 0 { return "Refill overdue" }
        if days == 0 { return "Refill today" }
        return "Next refill in \(days)d"
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.sRGB, red: 0.92, green: 0.95, blue: 1.0),
                    Color(.sRGB, red: 0.96, green: 0.98, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Text("💊")
                            .font(.system(size: 80))
                        
                        Text("\(userName)'s Medications")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                        
                        Text("Stay on top of your asthma care")
                            .font(.system(size: 20, weight: .regular, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                    }
                    .padding(.top, 40)
                    
                    Button(action: {
                        showAddMed = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 28))
                            
                            Text("ADD MEDICATION")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.cyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 30)
                    
                    if !medications.isEmpty {
                        HStack(spacing: 12) {
                            Label("\(medications.count) meds", systemImage: "pills.fill")
                            Label(upcomingRefillText, systemImage: "calendar.badge.clock")
                        }
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.23, green: 0.4, blue: 0.58))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.45))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.blue.opacity(0.15), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, 30)
                    }
                    
                    if medications.isEmpty {
                        EmptyMedicationState(onAddTap: {
                            showAddMed = true
                        })
                            .padding(.horizontal, 30)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(sortedMedications) { medication in
                                MedicationCard(
                                    medication: medication,
                                    onTap: {
                                        selectedMedication = medication
                                        showMedicationDetail = true
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 30)
                    }
                    
                    MedicationTipsCard(triggers: selectedTriggers)
                        .padding(.horizontal, 30)
                    
                    VStack(spacing: 16) {
                        Button(action: {
                            withAnimation {
                                router.backToDashboard()
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "house.fill")
                                    .font(.system(size: 24))
                                
                                Text("BACK TO DASHBOARD")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                }
            }
        }
        .sheet(isPresented: $showAddMed) {
            AddMedicationSheet(medications: $medications, isPresented: $showAddMed)
        }
        .sheet(isPresented: $showMedicationDetail) {
            if let medication = selectedMedication {
                MedicationDetailView(medication: medication, medications: $medications)
            }
        }
        .onAppear {
            loadSavedMedications()
        }
        .onChange(of: medications) { _ in
            saveMedications()
        }
    }
    
    private func loadSavedMedications() {
        guard !storedMedicationsData.isEmpty else {
            medications = []
            return
        }
        
        guard let data = storedMedicationsData.data(using: .utf8) else {
            medications = []
            return
        }
        
        do {
            medications = try JSONDecoder().decode([AsthmamedicalMedication].self, from: data)
        } catch {
            medications = []
        }
    }
    
    private func saveMedications() {
        do {
            let data = try JSONEncoder().encode(medications)
            storedMedicationsData = String(decoding: data, as: UTF8.self)
        } catch {
            // Keep existing stored data if encoding fails.
        }
    }
}

struct AsthmamedicalMedication: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    let name: String
    let type: MedicationType
    let frequency: String
    let dosage: String
    var lastUsed: Date
    let refillDate: Date
    let sideEffects: String
    let notes: String
}

enum MedicationType: String, Codable, CaseIterable, Identifiable {
    case rescue, maintenance, preventive
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .rescue: return "🔵"
        case .maintenance: return "🟤"
        case .preventive: return "🟢"
        }
    }
    
    var color: Color {
        switch self {
        case .rescue: return .blue
        case .maintenance: return .orange
        case .preventive: return .green
        }
    }
    
    var label: String {
        switch self {
        case .rescue: return "Rescue Inhaler"
        case .maintenance: return "Maintenance"
        case .preventive: return "Preventive"
        }
    }
}

struct EmptyMedicationState: View {
    let onAddTap: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("💊")
                .font(.system(size: 80))
            
            Text("No Medications Yet")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            
            Text("Add your asthma medications to keep track of doses, refills, and usage")
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                .multilineTextAlignment(.center)
            
            Button(action: onAddTap) {
                Label("Add your first medication", systemImage: "plus.circle.fill")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.gray.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                )
        )
    }
}

struct MedicationCard: View {
    let medication: AsthmamedicalMedication
    let onTap: () -> Void
    
    var daysUntilRefill: Int {
        Int(medication.refillDate.timeIntervalSinceNow / 86400)
    }
    
    var refillUrgency: Color {
        if daysUntilRefill < 3 { return .red }
        else if daysUntilRefill < 7 { return .orange }
        else { return .green }
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    Text(medication.type.icon)
                        .font(.system(size: 48))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(medication.name)
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                                
                                Text(medication.type.label)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("REFILL")
                                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Text(daysUntilRefill < 0 ? "EXPIRED" : "in \(daysUntilRefill)d")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(refillUrgency)
                            )
                        }
                        
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Image(systemName: "drop.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.blue)
                                
                                Text(medication.dosage)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                            }
                            
                            HStack(spacing: 4) {
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.orange)
                                
                                Text(medication.frequency)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color(.sRGB, red: 0.55, green: 0.62, blue: 0.72))
                        }
                        
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.green)
                            
                            Text("Used: \(medication.lastUsed.formatted(.dateTime.weekday(.abbreviated).hour().minute()))")
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundColor(Color(.sRGB, red: 0.5, green: 0.55, blue: 0.65))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(medication.type.color.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(medication.type.color.opacity(0.25), lineWidth: 1.5)
                    )
                    .shadow(color: medication.type.color.opacity(0.10), radius: 10, x: 0, y: 5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AddMedicationSheet: View {
    @Binding var medications: [AsthmamedicalMedication]
    @Binding var isPresented: Bool
    
    @State private var name: String = ""
    @State private var type: MedicationType = .rescue
    @State private var frequency: String = ""
    @State private var dosage: String = ""
    @State private var refillDays: Int = 7
    @State private var sideEffects: String = ""
    @State private var notes: String = ""
    
    private let quickFrequencies = ["As needed", "Once daily", "Twice daily"]
    
    private var canAdd: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !dosage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !frequency.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.sRGB, red: 0.95, green: 0.97, blue: 1.0)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        Group {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Medication Name")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                                
                                TextField("e.g., Salbutamol", text: $name)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .font(.system(size: 16, design: .rounded))
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Type")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                                
                                Picker("Type", selection: $type) {
                                    ForEach(MedicationType.allCases) { medicationType in
                                        Text(medicationType.label).tag(medicationType)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Dosage")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                                
                                TextField("e.g., 2 puffs", text: $dosage)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .font(.system(size: 16, design: .rounded))
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Frequency")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                                
                                TextField("e.g., Once daily", text: $frequency)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .font(.system(size: 16, design: .rounded))
                                
                                HStack(spacing: 8) {
                                    ForEach(quickFrequencies, id: \.self) { option in
                                        Button(action: {
                                            frequency = option
                                        }) {
                                            Text(option)
                                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 6)
                                                .background(
                                                    Capsule()
                                                        .fill(frequency == option ? Color.blue.opacity(0.2) : Color.gray.opacity(0.15))
                                                )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Refill in (days)")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                                
                                Stepper(value: $refillDays, in: 1...90) {
                                    Text("\(refillDays) days")
                                        .font(.system(size: 16, design: .rounded))
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Side Effects")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                                
                                TextEditor(text: $sideEffects)
                                    .frame(height: 80)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                                    .font(.system(size: 16, design: .rounded))
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                                
                                TextEditor(text: $notes)
                                    .frame(height: 80)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                                    .font(.system(size: 16, design: .rounded))
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Button(action: {
                            let newMed = AsthmamedicalMedication(
                                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                type: type,
                                frequency: frequency.trimmingCharacters(in: .whitespacesAndNewlines),
                                dosage: dosage.trimmingCharacters(in: .whitespacesAndNewlines),
                                lastUsed: Date(),
                                refillDate: Date().addingTimeInterval(TimeInterval(refillDays * 86400)),
                                sideEffects: sideEffects.trimmingCharacters(in: .whitespacesAndNewlines),
                                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
                            )
                            medications.append(newMed)
                            isPresented = false
                        }) {
                            Text("ADD MEDICATION")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(
                                    LinearGradient(
                                        colors: canAdd ? [.blue, .cyan] : [Color.gray.opacity(0.5), Color.gray.opacity(0.45)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                        }
                        .disabled(!canAdd)
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Add Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

struct MedicationDetailView: View {
    let medication: AsthmamedicalMedication
    @Binding var medications: [AsthmamedicalMedication]
    @Environment(\.dismiss) var dismiss
    
    private func markAsUsedNow() {
        guard let index = medications.firstIndex(where: { $0.id == medication.id }) else { return }
        medications[index].lastUsed = Date()
    }
    
    private func deleteMedication() {
        medications.removeAll { $0.id == medication.id }
        dismiss()
    }
    
    var body: some View {
        ZStack {
            Color(.sRGB, red: 0.95, green: 0.97, blue: 1.0)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                        Text(medication.type.icon)
                            .font(.system(size: 80))
                        
                        Text(medication.name)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                        
                        Text(medication.type.label)
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                    }
                    .padding(.top, 40)
                    
                    VStack(spacing: 16) {
                        DetailRow(label: "💧 Dosage", value: medication.dosage)
                        DetailRow(label: "⏰ Frequency", value: medication.frequency)
                        DetailRow(label: "✅ Last Used", value: medication.lastUsed.formatted(.dateTime.weekday(.wide).hour().minute()))
                        DetailRow(label: "⚠️ Side Effects", value: medication.sideEffects.isEmpty ? "Not added" : medication.sideEffects)
                        DetailRow(label: "📝 Notes", value: medication.notes.isEmpty ? "Not added" : medication.notes)
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.ultraThinMaterial)
                    )
                    .padding(.horizontal, 20)
                    
                    Button(action: {
                        markAsUsedNow()
                        dismiss()
                    }) {
                        Text("MARK AS USED NOW")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.18, green: 0.45, blue: 0.28))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.green.opacity(0.16))
                            .cornerRadius(14)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 20)
                    
                    Button(action: {
                        dismiss()
                    }) {
                        Text("CLOSE")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.blue)
                            .cornerRadius(16)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 20)
                    
                    Button(role: .destructive, action: {
                        deleteMedication()
                    }) {
                        Text("REMOVE MEDICATION")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.bottom, 20)
                }
            }
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
            
            Text(value)
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.5))
                .cornerRadius(12)
        }
    }
}

struct MedicationTipsCard: View {
    let triggers: [AsthmaTrigger]
    
    var tips: [String] {
        var tipsList = [
            "Set daily reminders for maintenance medications",
            "Always carry your rescue inhaler with you",
            "Never skip preventive medications even when feeling good"
        ]
        
        if triggers.contains(where: { $0.name == "Exercise" }) {
            tipsList.append("Use rescue inhaler 15 min before exercise")
        }
        
        if triggers.contains(where: { $0.name == "Cold Air" }) {
            tipsList.append("Have inhaler ready in winter or cold weather")
        }
        
        return tipsList
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("💡 MEDICATION TIPS")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            
            VStack(spacing: 12) {
                ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.green)
                        
                        Text(tip)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.3, green: 0.4, blue: 0.5))
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.green.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.green.opacity(0.3), lineWidth: 1.5)
                )
        )
    }
}

struct MedicationTrackerView_Previews: PreviewProvider {
    static var previews: some View {
        Text("MedicationTrackerView - Run full app")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
