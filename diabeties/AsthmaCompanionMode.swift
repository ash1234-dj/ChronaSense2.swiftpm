// FILE: AsthmaCompanionModeView.swift (FIXED - NO ERRORS)
// PURPOSE: 🌬️ Asthma Companion Mode - 7-Step Daily Protection Journey
// FEATURES: Risk prediction, personalized safety plan, emotional support, emergency help

import SwiftUI

struct AsthmaCompanionModeView: View {
    let userName: String
    let triggers: [AsthmaTrigger]
    let medicationAdherence: Int
    @Binding var isPresented: Bool
    
    @State private var currentStep: CompanionStep = .riskAnalysis
    @State private var riskLevel: AsthmaRiskLevel = .low  // ✅ FIXED: Use AsthmaRiskLevel
    @State private var safetyPlan: [SafetyAction] = []
    @State private var dailyLog: DailyLog = DailyLog()
    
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
            
            VStack(spacing: 0) {
                // HEADER
                HStack {
                    Text("🛡️ Companion Mode")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Spacer()
                    
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    }
                }
                .padding(30)
                .background(Color.white.opacity(0.5))
                
                // CONTENT BASED ON STEP
                ScrollView {
                    VStack(spacing: 30) {
                        switch currentStep {
                        case .riskAnalysis:
                            RiskAnalysisStep(
                                userName: userName,
                                triggers: triggers,
                                riskLevel: $riskLevel,
                                safetyPlan: $safetyPlan,
                                onContinue: {
                                    withAnimation {
                                        currentStep = .safetyPlan
                                    }
                                }
                            )
                            
                        case .safetyPlan:
                            SafetyPlanStep(
                                triggers: triggers,
                                safetyPlan: $safetyPlan,
                                onContinue: {
                                    withAnimation {
                                        currentStep = .medicationReminder
                                    }
                                }
                            )
                            
                        case .medicationReminder:
                            MedicationReminderStep(
                                triggers: triggers,
                                medicationAdherence: medicationAdherence,
                                onContinue: {
                                    withAnimation {
                                        currentStep = .guardianMode
                                    }
                                }
                            )
                            
                        case .guardianMode:
                            GuardianModeStep(
                                triggers: triggers,
                                riskLevel: riskLevel,
                                onLogSymptoms: {
                                    withAnimation {
                                        currentStep = .emergencySupport
                                    }
                                },
                                onContinue: {
                                    withAnimation {
                                        currentStep = .emotionalSupport
                                    }
                                }
                            )
                            
                        case .emergencySupport:
                            EmergencySupportStep(
                                onContinue: {
                                    withAnimation {
                                        currentStep = .emotionalSupport
                                    }
                                }
                            )
                            
                        case .emotionalSupport:
                            EmotionalComfortStep(
                                userName: userName,
                                triggers: triggers,
                                riskLevel: riskLevel,
                                onContinue: {
                                    withAnimation {
                                        currentStep = .learning
                                    }
                                }
                            )
                            
                        case .learning:
                            LearningStep(
                                triggers: triggers,
                                dailyLog: $dailyLog,
                                onContinue: {
                                    isPresented = false
                                }
                            )
                        }
                    }
                    .padding(30)
                }
                
                // PROGRESS INDICATOR
                HStack(spacing: 8) {
                    ForEach(CompanionStep.allCases, id: \.self) { step in
                        Circle()
                            .fill(step == currentStep ? Color.blue : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(20)
                .background(Color.white.opacity(0.3))
            }
        }
        .onAppear {
            calculateRiskLevel()
            generateSafetyPlan()
        }
    }
    
    private func calculateRiskLevel() {
        let severeCount = triggers.filter { $0.severity == .severe }.count
        let moderateCount = triggers.filter { $0.severity == .moderate }.count
        
        if severeCount >= 2 {
            riskLevel = .high
        } else if severeCount == 1 || moderateCount >= 2 {
            riskLevel = .moderate
        } else {
            riskLevel = .low
        }
    }
    
    private func generateSafetyPlan() {
        var plan: [SafetyAction] = []
        
        for trigger in triggers {
            switch trigger.name {
            case "Dust":
                plan.append(SafetyAction(
                    icon: "🧹",
                    title: "Avoid Dust",
                    tips: ["Keep windows closed", "Use HEPA filter", "Wear mask outdoors"]
                ))
            case "Stress":
                plan.append(SafetyAction(
                    icon: "🧘",
                    title: "Reduce Stress",
                    tips: ["Try 2-minute calming breath", "Practice meditation", "Take breaks"]
                ))
            case "Cold Air":
                plan.append(SafetyAction(
                    icon: "❄️",
                    title: "Protect from Cold",
                    tips: ["Wear scarf over mouth", "Stay indoors when very cold", "Use warm layers"]
                ))
            case "Exercise":
                plan.append(SafetyAction(
                    icon: "🏃",
                    title: "Exercise Safely",
                    tips: ["Use inhaler 15 min before", "Warm up gradually", "Choose indoor activities"]
                ))
            default:
                plan.append(SafetyAction(
                    icon: trigger.emoji,
                    title: "Avoid \(trigger.name)",
                    tips: ["Stay aware", "Keep trigger sources away", "Monitor symptoms"]
                ))
            }
        }
        
        safetyPlan = plan
    }
}

// MARK: - STEP 1: Risk Analysis
struct RiskAnalysisStep: View {
    let userName: String
    let triggers: [AsthmaTrigger]
    @Binding var riskLevel: AsthmaRiskLevel  // ✅ FIXED
    @Binding var safetyPlan: [SafetyAction]
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                Text("📊")
                    .font(.system(size: 64))
                
                Text("Today's Risk Analysis")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text("Based on your selected triggers")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            }
            
            VStack(spacing: 20) {
                HStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Text(riskLevel.emoji)
                            .font(.system(size: 60))
                        
                        Text(riskLevel.label)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(riskLevel.color)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your Risk Level Today")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                        
                        Text(riskLevel.message)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        
                        HStack(spacing: 8) {
                            ForEach(triggers.prefix(3), id: \.name) { trigger in
                                Text(trigger.emoji)
                                    .font(.system(size: 20))
                                    .padding(8)
                                    .background(trigger.severity.color.opacity(0.2))
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding(24)
                .background(Color.white.opacity(0.5))
                .cornerRadius(20)
            }
            
            Button(action: onContinue) {
                Text("Next: See Your Safety Plan →")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.blue)
                    .cornerRadius(16)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

// MARK: - STEP 2: Safety Plan
struct SafetyPlanStep: View {
    let triggers: [AsthmaTrigger]
    @Binding var safetyPlan: [SafetyAction]
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("🛡️")
                    .font(.system(size: 48))
                
                Text("Your Personalized Safety Plan")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text("Real, actionable protection for today")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            }
            
            ForEach(safetyPlan, id: \.title) { action in
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Text(action.icon)
                            .font(.system(size: 32))
                        
                        Text(action.title)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        
                        Spacer()
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(action.tips, id: \.self) { tip in
                            HStack(spacing: 8) {
                                Text("•")
                                    .foregroundColor(.blue)
                                Text(tip)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                            }
                        }
                    }
                }
                .padding(16)
                .background(Color.white.opacity(0.5))
                .cornerRadius(16)
            }
            
            Button(action: onContinue) {
                Text("Next: Medication Reminder →")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.blue)
                    .cornerRadius(16)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

// MARK: - STEP 3: Medication Reminder
struct MedicationReminderStep: View {
    let triggers: [AsthmaTrigger]
    let medicationAdherence: Int
    let onContinue: () -> Void
    
    struct MedicationReminderEntry: Identifiable {
        let id: String
        let time: String
        let medication: String
        let icon: String
        
        init(time: String, medication: String, icon: String) {
            self.id = "\(time)-\(medication)"
            self.time = time
            self.medication = medication
            self.icon = icon
        }
    }
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("💊")
                    .font(.system(size: 48))
                
                Text("Medication Reminder")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            }
            
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Adherence")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                        
                        Text("\(medicationAdherence)%")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(medicationAdherence >= 90 ? .green : .orange)
                    }
                    
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 100, height: 100)
                        
                        Circle()
                            .trim(from: 0, to: CGFloat(medicationAdherence) / 100)
                            .stroke(
                                LinearGradient(
                                    colors: [.green, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 8
                            )
                            .frame(width: 100, height: 100)
                            .rotationEffect(.degrees(-90))
                    }
                }
                .padding(20)
                .background(Color.white.opacity(0.5))
                .cornerRadius(16)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Today's Reminders:")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    ForEach(dynamicReminders) { reminder in
                        ReminderItem(
                            time: reminder.time,
                            medication: reminder.medication,
                            icon: reminder.icon
                        )
                    }
                }
                .padding(16)
                .background(Color.blue.opacity(0.08))
                .cornerRadius(16)
            }
            
            Button(action: onContinue) {
                Text("Next: Guardian Mode →")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.blue)
                    .cornerRadius(16)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    private var dynamicReminders: [MedicationReminderEntry] {
        var reminders: [MedicationReminderEntry] = [
            MedicationReminderEntry(time: "8:00 AM", medication: "Daily Controller Inhaler", icon: "💙"),
            MedicationReminderEntry(time: "Evening", medication: "Check Peak Flow", icon: "📊"),
            MedicationReminderEntry(time: "As Needed", medication: "Rescue Inhaler Ready?", icon: "🚨")
        ]
        
        if hasTrigger("Exercise") {
            reminders.insert(
                MedicationReminderEntry(
                    time: "15 min before activity",
                    medication: "Use reliever inhaler before exercise",
                    icon: "🏃"
                ),
                at: 1
            )
        } else if hasAnyTrigger(["Cold Air", "Smoke", "Pollen", "Mold", "Dust"]) {
            reminders.insert(
                MedicationReminderEntry(
                    time: "Before outdoor time",
                    medication: "Carry rescue inhaler + spacer",
                    icon: "🫁"
                ),
                at: 1
            )
        }
        
        if hasAnyTrigger(["Mold", "Dust", "Pet Dander"]) {
            reminders.append(
                MedicationReminderEntry(
                    time: "Night",
                    medication: "Rinse nose/airway and keep inhaler bedside",
                    icon: "🌙"
                )
            )
        } else if hasTrigger("Stress") {
            reminders.append(
                MedicationReminderEntry(
                    time: "After school/work",
                    medication: "2-minute calm breathing + medication check",
                    icon: "🧘"
                )
            )
        }
        
        return Array(reminders.prefix(5))
    }
    
    private func hasTrigger(_ name: String) -> Bool {
        triggers.contains { $0.name == name }
    }
    
    private func hasAnyTrigger(_ names: [String]) -> Bool {
        triggers.contains { names.contains($0.name) }
    }
}

// MARK: - STEP 4: Guardian Mode
struct GuardianModeStep: View {
    let triggers: [AsthmaTrigger]
    let riskLevel: AsthmaRiskLevel  // ✅ FIXED
    let onLogSymptoms: () -> Void
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("👁️")
                    .font(.system(size: 48))
                
                Text("Guardian Mode Activated")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text("The app is watching over you")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            }
            
            VStack(spacing: 16) {
                GuardianFeature(
                    icon: "📱",
                    title: "Symptom Detection",
                    description: "Log symptoms anytime → updates for \(triggerSummaryLabel)"
                )
                
                GuardianFeature(
                    icon: "⚠️",
                    title: "Smart Alerts",
                    description: smartAlertMessage
                )
                
                GuardianFeature(
                    icon: "💪",
                    title: "Instant Help",
                    description: instantHelpMessage
                )
            }
            
            VStack(spacing: 12) {
                Button(action: onLogSymptoms) {
                    HStack(spacing: 12) {
                        Text("📝")
                            .font(.system(size: 20))
                        Text("Log Symptoms Now")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.orange)
                    .cornerRadius(16)
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: onContinue) {
                    Text("Next: Emotional Support →")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.blue)
                        .cornerRadius(16)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    private var triggerSummaryLabel: String {
        let names = triggers.map(\.name)
        if names.isEmpty { return "your risk level instantly" }
        if names.count == 1 { return "\(names[0]) risk instantly" }
        if names.count == 2 { return "\(names[0]) + \(names[1]) risks instantly" }
        return "\(names[0]), \(names[1]) and others instantly"
    }
    
    private var smartAlertMessage: String {
        let severeTriggers = triggers.filter { $0.severity == .severe }
        if severeTriggers.count >= 2 {
            return "\"\(severeTriggers[0].name) + \(severeTriggers[1].name) risk high today — keep rescue inhaler close\""
        }
        if let topTrigger = topPriorityTrigger {
            return "\"\(topTrigger.name) exposure risk today — follow your safety plan\""
        }
        return "\"Risk check active today — stay alert\""
    }
    
    private var instantHelpMessage: String {
        if riskLevel == .high {
            return "Breathing exercise + emergency steps ready in one tap"
        }
        if hasTrigger("Exercise") || hasTrigger("Cold Air") {
            return "Quick breathing reset ready before or after exposure"
        }
        return "Breathing exercise ready if you need it"
    }
    
    private func severityRank(_ severity: AsthmaSeverity) -> Int {
        switch severity {
        case .severe: return 3
        case .moderate: return 2
        case .mild: return 1
        }
    }
    
    private var topPriorityTrigger: AsthmaTrigger? {
        triggers.max { severityRank($0.severity) < severityRank($1.severity) }
    }
    
    private func hasTrigger(_ name: String) -> Bool {
        triggers.contains { $0.name == name }
    }
}

// MARK: - STEP 5: Emergency Support
struct EmergencySupportStep: View {
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("🚨")
                    .font(.system(size: 64))
                
                Text("Emergency Support Ready")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text("We're here if you need help")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            }
            
            VStack(spacing: 16) {
                Text("If you feel breathless:")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                VStack(alignment: .leading, spacing: 12) {
                    EmergencyItem(number: "1", text: "Tap \"I'm Having Trouble Breathing\"")
                    EmergencyItem(number: "2", text: "App launches guided breathing exercise")
                    EmergencyItem(number: "3", text: "Calming visuals & inhaler reminder")
                    EmergencyItem(number: "4", text: "See emergency instructions")
                }
                
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.green)
                    
                    Text("This reduces panic and keeps you safe")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                }
                .padding(16)
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            }
            
            Button(action: onContinue) {
                Text("Next: Emotional Comfort →")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.blue)
                    .cornerRadius(16)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

// MARK: - STEP 6: Emotional Support
struct EmotionalComfortStep: View {
    let userName: String
    let triggers: [AsthmaTrigger]
    let riskLevel: AsthmaRiskLevel  // ✅ FIXED
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("💙")
                    .font(.system(size: 48))
                
                Text("You're Safe")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text("Let's breathe together, \(userName)")
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            }
            
            VStack(spacing: 16) {
                ComfortMessage(
                    icon: "✨",
                    message: "You're doing great managing \(focusMessage)"
                )
                
                ComfortMessage(
                    icon: "🛡️",
                    message: reassuranceMessage
                )
                
                ComfortMessage(
                    icon: "💪",
                    message: "You have the tools to stay safe even with \(triggerTone)"
                )
            }
            
            VStack(spacing: 12) {
                Text("Remember:")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(finalComfortLine)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                    .padding(16)
                    .background(Color.purple.opacity(0.08))
                    .cornerRadius(12)
            }
            
            Button(action: onContinue) {
                Text("Next: Daily Learning →")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.blue)
                    .cornerRadius(16)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    private var focusMessage: String {
        guard let topTrigger = topPriorityTrigger else {
            return "your asthma"
        }
        return "\(topTrigger.name.lowercased()) triggers"
    }
    
    private var reassuranceMessage: String {
        switch riskLevel {
        case .high:
            return "Your high-risk day plan is active and ready"
        case .moderate:
            return "You're prepared for today with your trigger plan"
        case .low:
            return "You're in a strong place today, keep your routine"
        }
    }
    
    private var triggerTone: String {
        let names = triggers.map(\.name)
        if names.isEmpty { return "unexpected triggers" }
        if names.count == 1 { return names[0] }
        if names.count == 2 { return "\(names[0]) and \(names[1])" }
        return "\(names[0]), \(names[1]) and more"
    }
    
    private var finalComfortLine: String {
        if triggers.isEmpty {
            return "Asthma does not define you. You're prepared, calm, and in control."
        }
        return "Asthma doesn't define you. Even with \(triggerTone), you're prepared and supported today."
    }
    
    private func severityRank(_ severity: AsthmaSeverity) -> Int {
        switch severity {
        case .severe: return 3
        case .moderate: return 2
        case .mild: return 1
        }
    }
    
    private var topPriorityTrigger: AsthmaTrigger? {
        triggers.max { severityRank($0.severity) < severityRank($1.severity) }
    }
}

// MARK: - STEP 7: Learning
struct LearningStep: View {
    let triggers: [AsthmaTrigger]
    @Binding var dailyLog: DailyLog
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("📚")
                    .font(.system(size: 48))
                
                Text("Daily Learning")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text("Help us learn to protect you better")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            }
            
            VStack(spacing: 16) {
                Text("At the end of each day, log:")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                LearningItem(icon: "😤", text: symptomPrompt)
                LearningItem(icon: "🌡️", text: exposurePrompt)
                LearningItem(icon: "💊", text: medicationPrompt)
                
                HStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 20))
                        .foregroundColor(.blue)
                    
                    Text(predictionHint)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                }
                .padding(16)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
            
            Button(action: onContinue) {
                HStack(spacing: 12) {
                    Text("🎯")
                        .font(.system(size: 20))
                    Text("Ready to Start the Day Protected")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                    Spacer()
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.cyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    private var symptomPrompt: String {
        guard let topTrigger = topPriorityTrigger else {
            return "Symptoms you experienced"
        }
        return "Symptoms after \(topTrigger.name.lowercased()) exposure"
    }
    
    private var exposurePrompt: String {
        let names = triggerNames
        if names.isEmpty {
            return "Trigger exposure throughout day"
        }
        return "Exposure windows for \(names)"
    }
    
    private var medicationPrompt: String {
        if hasTrigger("Exercise") {
            return "Controller + pre-exercise inhaler usage"
        }
        if hasAnyTrigger(["Smoke", "Pollen", "Mold", "Dust", "Cold Air"]) {
            return "Controller and rescue inhaler usage"
        }
        return "Medications you took"
    }
    
    private var predictionHint: String {
        let names = triggerNames
        if names.isEmpty {
            return "Tomorrow's predictions become smarter"
        }
        return "Tomorrow's \(names) predictions become smarter"
    }
    
    private var triggerNames: String {
        let names = triggers.prefix(3).map(\.name)
        if names.isEmpty { return "" }
        if names.count == 1 { return names[0] }
        if names.count == 2 { return "\(names[0]) and \(names[1])" }
        return "\(names[0]), \(names[1]) and \(names[2])"
    }
    
    private func severityRank(_ severity: AsthmaSeverity) -> Int {
        switch severity {
        case .severe: return 3
        case .moderate: return 2
        case .mild: return 1
        }
    }
    
    private var topPriorityTrigger: AsthmaTrigger? {
        triggers.max { severityRank($0.severity) < severityRank($1.severity) }
    }
    
    private func hasTrigger(_ name: String) -> Bool {
        triggers.contains { $0.name == name }
    }
    
    private func hasAnyTrigger(_ names: [String]) -> Bool {
        triggers.contains { names.contains($0.name) }
    }
}

// MARK: - Supporting Views
struct ReminderItem: View {
    let time: String
    let medication: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 24))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(time)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                
                Text(medication)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(.green)
        }
        .padding(12)
        .background(Color.white.opacity(0.3))
        .cornerRadius(10)
    }
}

struct GuardianFeature: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 28))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(description)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.5))
        .cornerRadius(12)
    }
}

struct EmergencyItem: View {
    let number: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.red)
                .frame(width: 32, height: 32)
                .overlay(
                    Text(number)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                )
            
            Text(text)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            
            Spacer()
        }
    }
}

struct ComfortMessage: View {
    let icon: String
    let message: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 28))
            
            Text(message)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.5))
        .cornerRadius(12)
    }
}

struct LearningItem: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 24))
            
            Text(text)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.5))
        .cornerRadius(12)
    }
}

// MARK: - Preview
struct AsthmaCompanionModeView_Previews: PreviewProvider {
    static var previews: some View {
        Text("Companion Mode - Run full app")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
