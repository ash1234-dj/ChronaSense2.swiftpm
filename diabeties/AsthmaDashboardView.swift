// FILE: AsthmaDashboardView.swift (INTEGRATED - Triggers + Companion Mode)
// PURPOSE: Dashboard with inline trigger selection + Asthma Companion Mode
// FEATURES: 100% offline, risk prediction, personalized safety plan, emotional support

import SwiftUI

typealias CSAsthmaTrigger = AsthmaTrigger

struct AsthmaDashboardView: View {
    let selectedMode: HealthMode
    let userName: String
    @State var selectedTriggers: [CSAsthmaTrigger]
    @ObservedObject var router: AppRouter
    
    // Companion Mode state
    @State private var companionModeEnabled: Bool = false
    @State private var showCompanionMode: Bool = false
    @State private var showTriggerSelector: Bool = false
    @State private var showEducation: CSAsthmaTrigger? = nil
    @State private var showRenameSheet: Bool = false
    @State private var renameDraft: String = ""
    @State private var selectedAsthmaTab: Int = 0
    
    // Storage
    @AppStorage("asthmaCTRLScore") private var actScore: Int = 0
    @AppStorage("asthmaStreak") private var streak: Int = 0
    @AppStorage("asthmaSafeDaysLastVisit") private var safeDaysLastVisit: String = ""
    @AppStorage("lastSymptomLog") private var lastSymptomLog: String = ""
    @AppStorage("medicationAdherence") private var medicationAdherence: Int = 100
    
    // All available triggers database
    let allTriggers: [CSAsthmaTrigger] = [
        CSAsthmaTrigger(
            name: "Pollen",
            emoji: "🌼",
            severity: .severe,
            category: .environmental,
            education: "Pollen particles enter lungs → Airways inflame → Breathing gets harder. Worst at 5-10 AM."
        ),
        CSAsthmaTrigger(
            name: "Dust",
            emoji: "💨",
            severity: .moderate,
            category: .environmental,
            education: "Dust mites trigger immune response. Keep rooms clean and use air purifiers."
        ),
        CSAsthmaTrigger(
            name: "Smoke",
            emoji: "🚬",
            severity: .severe,
            category: .environmental,
            education: "Smoke irritates airways directly. Avoid secondhand smoke and pollution areas."
        ),
        CSAsthmaTrigger(
            name: "Pet Dander",
            emoji: "🐕",
            severity: .moderate,
            category: .allergen,
            education: "Animal proteins trigger allergies. Keep pets out of bedroom if possible."
        ),
        CSAsthmaTrigger(
            name: "Cold Air",
            emoji: "❄️",
            severity: .moderate,
            category: .weather,
            education: "Cold air tightens airways. Wear a scarf over mouth in winter."
        ),
        CSAsthmaTrigger(
            name: "Humidity",
            emoji: "💧",
            severity: .mild,
            category: .weather,
            education: "High humidity helps mold grow. Use dehumidifiers in damp areas."
        ),
        CSAsthmaTrigger(
            name: "Exercise",
            emoji: "🏃",
            severity: .moderate,
            category: .activity,
            education: "Physical activity increases breathing rate. Use inhaler 15 min before exercise."
        ),
        CSAsthmaTrigger(
            name: "Stress",
            emoji: "😰",
            severity: .moderate,
            category: .activity,
            education: "Anxiety can trigger symptoms. Practice breathing exercises daily."
        ),
        CSAsthmaTrigger(
            name: "Mold",
            emoji: "🍄",
            severity: .severe,
            category: .allergen,
            education: "Mold spores inflame lungs. Fix leaks and ventilate bathrooms well."
        ),
        CSAsthmaTrigger(
            name: "Strong Odors",
            emoji: "🌸",
            severity: .mild,
            category: .environmental,
            education: "Perfumes and cleaners can irritate. Use fragrance-free products."
        )
    ]
    
    var riskLevel: RiskLevel {
        if selectedTriggers.isEmpty {
            return .low
        }
        let severeCount = selectedTriggers.filter { $0.severity == .severe }.count
        let moderateCount = selectedTriggers.filter { $0.severity == .moderate }.count
        
        if severeCount >= 2 {
            return .high
        } else if severeCount == 1 || moderateCount >= 2 {
            return .moderate
        } else {
            return .low
        }
    }
    
var body: some View {
    ZStack {
        LinearGradient(
            colors: [
                Color(.sRGB, red: 0.92, green: 0.95, blue: 1.0),
                Color(.sRGB, red: 0.96, green: 0.98, blue: 1.0),
                Color(.sRGB, red: 0.95, green: 0.99, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()

        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Hello, \(userName)! 🫁")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))

                    Text("Your asthma control journey")
                        .font(.system(size: 20, weight: .regular, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                }

                Spacer()

                HStack(spacing: 8) {
                    Text("🔥")
                        .font(.system(size: 32))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(streak)")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(Color.orange)

                        Text("SAFE DAYS")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                        )
                )
                
                Button(action: {
                    renameDraft = userName
                    showRenameSheet = true
                }) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                        .padding(6)
                        .background(Circle().fill(Color.white.opacity(0.75)))
                }
            }
            .padding(.horizontal, 30)
            .padding(.top, 40)

            TabView(selection: $selectedAsthmaTab) {
                ScrollView {
                    VStack(spacing: 24) {
                        if !selectedTriggers.isEmpty && companionModeEnabled {
                            CompanionModeCard(
                                userName: userName,
                                riskLevel: riskLevel,
                                triggers: selectedTriggers,
                                onTap: { showCompanionMode = true }
                            )
                            .padding(.horizontal, 30)
                            .padding(.top, 20)
                        }

                        TriggerSelectorCard(
                            allTriggers: allTriggers,
                            selectedTriggers: $selectedTriggers,
                            showSelector: $showTriggerSelector,
                            showEducation: $showEducation
                        )
                        .padding(.horizontal, 30)
                        .padding(.top, companionModeEnabled ? 0 : 20)

                        if !selectedTriggers.isEmpty && !companionModeEnabled {
                            Button(action: {
                                withAnimation {
                                    companionModeEnabled = true
                                }
                            }) {
                                HStack(spacing: 12) {
                                    Text("🛡️")
                                        .font(.system(size: 28))

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Start Asthma Companion Mode")
                                            .font(.system(size: 18, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)

                                        Text("Get protected daily with calculated insights")
                                            .font(.system(size: 14, weight: .regular, design: .rounded))
                                            .foregroundColor(.white.opacity(0.9))
                                    }

                                    Spacer()

                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.white)
                                }
                                .padding(20)
                                .background(
                                    LinearGradient(
                                        colors: [Color.blue, Color.cyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                                .shadow(color: Color.blue.opacity(0.4), radius: 12, x: 0, y: 6)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 30)
                        }
                    }
                }
                .tag(0)
                .tabItem {
                    Label("Your Triggers", systemImage: "exclamationmark.triangle")
                }

                ScrollView {
                    VStack(spacing: 16) {
                        ASDAsthmaActionCard(
                            icon: "🛡️",
                            title: "TRIGGER GUARD",
                            subtitle: "Smart offline assistant",
                            actionColor: Color.blue
                        ) {
                            withAnimation {
                                router.navigateToTriggerGuard()
                            }
                        }

                        ASDAsthmaActionCard(
                            icon: "💊",
                            title: "MEDICATIONS",
                            subtitle: "Track inhalers & doses",
                            actionColor: Color.purple
                        ) {
                            withAnimation {
                                router.navigateToMedicationTracker()
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)
                }
                .tag(1)
                .tabItem {
                    Label("Guard + Meds", systemImage: "shield.lefthalf.filled")
                }

                ScrollView {
                    VStack(spacing: 16) {
                        ASDAsthmaActionCard(
                            icon: "🌬️",
                            title: "BREATHE NOW",
                            subtitle: "Rescue breathing exercise",
                            actionColor: Color.green
                        ) {
                            withAnimation {
                                router.navigateToBreathingExercise(trigger: nil)
                            }
                        }

                        ASDAsthmaActionCard(
                            icon: "🚨",
                            title: "EMERGENCY",
                            subtitle: "I'm Having Trouble Breathing",
                            actionColor: Color.red
                        ) {
                            withAnimation {
                                router.navigateToEmergencyPlan()
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)
                }
                .tag(2)
                .tabItem {
                    Label("Breathe + SOS", systemImage: "cross.case.fill")
                }
            }

            Button(action: {
                withAnimation {
                    router.backToIntro()
                }
            }) {
                Text("← Back to Home")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.5, green: 0.45, blue: 0.55))
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.vertical, 20)
        }
    }
    .fullScreenCover(isPresented: $showCompanionMode) {
        AsthmaCompanionModeView(
            userName: userName,
            triggers: selectedTriggers,
            medicationAdherence: medicationAdherence,
            isPresented: $showCompanionMode
        )
    }
    .sheet(item: $showEducation) { trigger in
        EducationalCardSheet(trigger: trigger, isPresented: $showEducation)
    }
    .sheet(isPresented: $showRenameSheet) {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Edit your name")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                
                TextField("Enter your name", text: $renameDraft)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.1))
                    )
                
                Button("Save") {
                    router.updateUserName(renameDraft)
                    showRenameSheet = false
                }
                .buttonStyle(.borderedProminent)
                .disabled(renameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                
                Spacer()
            }
            .padding(20)
        }
        .presentationDetents([.height(220)])
    }
    .onAppear {
        refreshSafeDaysCounter()
    }
}
}

private extension AsthmaDashboardView {
    var todayStamp: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }
    
    func refreshSafeDaysCounter() {
        guard safeDaysLastVisit != todayStamp else { return }
        streak += 1
        safeDaysLastVisit = todayStamp
    }
}
// MARK: - Trigger Selector Card (Inline in Dashboard)
struct TriggerSelectorCard: View {
    let allTriggers: [AsthmaTrigger]
    @Binding var selectedTriggers: [AsthmaTrigger]
    @Binding var showSelector: Bool
    @Binding var showEducation: AsthmaTrigger?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("YOUR TRIGGERS")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                
                Spacer()
                
                Button(action: { showSelector.toggle() }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 16))
                        Text(selectedTriggers.isEmpty ? "Select" : "Edit")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.blue)
                }
            }
            
            if selectedTriggers.isEmpty {
                VStack(spacing: 12) {
                    Text("📋")
                        .font(.system(size: 40))
                    
                    Text("Select your asthma triggers")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("Tap \"Select\" to identify your triggers and get personalized protection")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(20)
                .background(Color.blue.opacity(0.08))
                .cornerRadius(16)
            } else {
                VStack(spacing: 12) {
                    ForEach(Array(selectedTriggers.prefix(3))) { trigger in
                        HStack(spacing: 12) {
                            Text(trigger.emoji)
                                .font(.system(size: 24))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(trigger.name)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                                
                                Text(trigger.severity.rawValue.uppercased())
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundColor(trigger.severity.color)
                            }
                            
                            Spacer()
                            
                            Button(action: { showEducation = trigger }) {
                                Image(systemName: "info.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.blue.opacity(0.6))
                            }
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.5))
                        .cornerRadius(12)
                    }
                    
                    if selectedTriggers.count > 3 {
                        Text("+\(selectedTriggers.count - 3) more")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.blue)
                            .padding(8)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
        .sheet(isPresented: $showSelector) {
            TriggerSelectorSheet(
                allTriggers: allTriggers,
                selectedTriggers: $selectedTriggers,
                isPresented: $showSelector,
                showEducation: $showEducation
            )
        }
    }
}

// MARK: - Companion Mode Card (Shows when enabled)
struct CompanionModeCard: View {
    let userName: String
    let riskLevel: RiskLevel
    let triggers: [AsthmaTrigger]
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🛡️ COMPANION MODE ACTIVE")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .tracking(0.3)
                        
                        Text("You're protected today")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(riskLevel.emoji)
                            .font(.system(size: 40))
                        
                        Text(riskLevel.label)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Text(riskLevel.message)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.95))
                }
                .padding(12)
                .background(Color.white.opacity(0.2))
                .cornerRadius(12)
            }
            .padding(24)
            .background(
                LinearGradient(
                    colors: [riskLevel.color, riskLevel.color.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(24)
            .shadow(color: riskLevel.color.opacity(0.4), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Trigger Selector Sheet
struct TriggerSelectorSheet: View {
    let allTriggers: [AsthmaTrigger]
    @Binding var selectedTriggers: [AsthmaTrigger]
    @Binding var isPresented: Bool
    @Binding var showEducation: AsthmaTrigger?
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.92, green: 0.95, blue: 1.0),
                    Color(red: 0.96, green: 0.98, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    Text("Select Your Triggers")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Spacer()
                    
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 30)
                
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 5), spacing: 16) {
                        ForEach(allTriggers, id: \.name) { trigger in
                            DashboardTriggerCard(
                                trigger: trigger,
                                isSelected: selectedTriggers.contains(trigger)
                            ) {
                                toggleTrigger(trigger)
                            } onInfoTap: {
                                showEducation = trigger
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                }
                
                Button(action: { isPresented = false }) {
                    Text("DONE")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.blue)
                        .cornerRadius(16)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 30)
            }
        }
    }
    
    private func toggleTrigger(_ trigger: AsthmaTrigger) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if let index = selectedTriggers.firstIndex(of: trigger) {
                selectedTriggers.remove(at: index)
            } else {
                selectedTriggers.append(trigger)
            }
        }
    }
}

// MARK: - Trigger Card
struct DashboardTriggerCard: View {
    let trigger: AsthmaTrigger
    let isSelected: Bool
    let action: () -> Void
    let onInfoTap: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                HStack {
                    Spacer()
                    Button(action: onInfoTap) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.blue.opacity(0.7))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                Text(trigger.emoji)
                    .font(.system(size: 40))
                
                Text(trigger.name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    .lineLimit(1)
                
                Text(trigger.severity.rawValue.uppercased())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(trigger.severity.color))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 130)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected ? trigger.severity.color : Color.white.opacity(0.5),
                                lineWidth: isSelected ? 3 : 1.5
                            )
                    )
                    .shadow(color: .black.opacity(isSelected ? 0.15 : 0.06), radius: isSelected ? 10 : 6, x: 0, y: 3)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Educational Card Sheet
struct EducationalCardSheet: View {
    let trigger: AsthmaTrigger
    @Binding var isPresented: AsthmaTrigger?
    
    var body: some View {
        ZStack {
            Color(red: 0.92, green: 0.95, blue: 1.0)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text(trigger.emoji)
                    .font(.system(size: 80))
                
                Text("\(trigger.name) Explained")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(trigger.education)
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                Button(action: { isPresented = nil }) {
                    Text("GOT IT!")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(trigger.severity.color)
                        .cornerRadius(16)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 50)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Asthma Action Card
struct ASDAsthmaActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let actionColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                Text(icon)
                    .font(.system(size: 40))
                
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                    .lineLimit(2)
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(actionColor)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 160)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(actionColor.opacity(0.3), lineWidth: 1.5)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Models
enum DashboardRiskLevel {
    case low, moderate, high
    
    var emoji: String {
        switch self {
        case .low: return "✅"
        case .moderate: return "⚠️"
        case .high: return "🆘"
        }
    }
    
    var label: String {
        switch self {
        case .low: return "LOW"
        case .moderate: return "MODERATE"
        case .high: return "HIGH"
        }
    }
    
    var message: String {
        switch self {
        case .low:
            return "Low risk today. You're in good shape!"
        case .moderate:
            return "Moderate risk today. Stay aware of your triggers."
        case .high:
            return "High risk detected. Extra precautions recommended."
        }
    }
    
    var color: Color {
        switch self {
        case .low: return .green
        case .moderate: return .orange
        case .high: return .red
        }
    }
}

// MARK: - Preview
struct AsthmaDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        Text("AsthmaDashboardView - Integrated")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
