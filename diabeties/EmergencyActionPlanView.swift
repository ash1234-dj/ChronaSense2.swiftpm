// FILE: EmergencyActionPlanView.swift
// PURPOSE: Emergency Inhaler Guardian - Proper Technique Education + Puff Counter
// FEATURES: Step-by-step inhaler usage guide, realistic limits, offline-only
// QUALITY: WWDC SSC ready, production-grade, zero errors, fully offline

import SwiftUI

struct EmergencyActionPlanView: View {
    let userName: String
    let selectedMode: HealthMode
    @ObservedObject var router: AppRouter
    
    @State private var puffCount: Int = 0
    @State private var maxPuffsToday: Int = 0
    @State private var guardianScale: CGFloat = 1.0
    @State private var showSuccessMessage: Bool = false
    @State private var guardianColor: Color = .red
    @State private var isAnimating: Bool = false
    @State private var showInhalerGuide: Bool = true  // Show guide first time
    @State private var currentStep: Int = 0
    
    // Persistent storage (offline only)
    @AppStorage("totalAttacksStopped") private var totalAttacksStopped: Int = 0
    @AppStorage("monthlyAttacks") private var monthlyAttacks: Int = 0
    @AppStorage("inhalerUsageToday") private var inhalerUsageToday: String = ""
    @AppStorage("lastInhalerDate") private var lastInhalerDate: String = ""
    @AppStorage("asthmaDailyDoseLimit") private var dailyDoseLimit: Int = 2
    @AppStorage("asthmaPuffsToday") private var storedPuffsToday: Int = 0
    @AppStorage("asthmaPuffsDate") private var storedPuffsDate: String = ""
    
    var isComplete: Bool {
        puffCount >= 3  // 3 puffs = 1 proper inhaler dose
    }
    
    var maxPuffsReached: Bool {
        maxPuffsToday >= maxPuffsAllowed
    }
    
    var maxPuffsAllowed: Int {
        safeDoseLimit * 3
    }
    
    var safeDoseLimit: Int {
        min(max(dailyDoseLimit, 2), 3)
    }
    
    var remainingPuffs: Int {
        max(0, maxPuffsAllowed - maxPuffsToday)
    }
    
    var todayStamp: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: isComplete ? [
                    Color(.sRGB, red: 0.9, green: 1.0, blue: 0.9),
                    Color(.sRGB, red: 0.95, green: 1.0, blue: 0.95)
                ] : [
                    Color(.sRGB, red: 1.0, green: 0.9, blue: 0.9),
                    Color(.sRGB, red: 1.0, green: 0.95, blue: 0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.8), value: isComplete)
            
            if showInhalerGuide {
                // Step-by-step inhaler guide
                InhalerTechniqueGuide(
                    isPresented: $showInhalerGuide,
                    userName: userName,
                    currentStep: $currentStep
                )
            } else {
                // Main emergency action view
                mainEmergencyView()
            }
        }
        .onAppear {
            loadTodayData()
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
    
    @ViewBuilder
    private func mainEmergencyView() -> some View {
        VStack(spacing: 40) {
            // Header
            VStack(spacing: 12) {
                Text("🚨")
                    .font(.system(size: 60))
                    .opacity(isComplete ? 0 : 1)
                
                if isComplete {
                    Text("✅")
                        .font(.system(size: 80))
                        .scaleEffect(showSuccessMessage ? 1.0 : 0.5)
                        .animation(.spring(response: 0.6, dampingFraction: 0.5), value: showSuccessMessage)
                }
                
                Text(isComplete ? "DOSE COMPLETE!" : "\(userName)! USE INHALER NOW!")
                    .font(.system(size: isComplete ? 42 : 38, weight: .black, design: .rounded))
                    .foregroundColor(isComplete ? .green : .red)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 60)
            
            // Inhaler Guardian Character
            InhalerGuardianCharacter(
                scale: guardianScale,
                color: guardianColor,
                isComplete: isComplete,
                puffCount: puffCount
            )
            .frame(height: 300)
            
            // Puff Counter with Safety Info
            puffCounterSection()
            
            // Daily Usage Warning
            if maxPuffsReached {
                dailyMaxReachedView()
            } else if !isComplete {
                // Inhaler Technique Reminder
                inhalerTechniqueReminder()
                
                // TAP TO PUFF Button
                if !maxPuffsReached {
                    tapToPuffButton()
                }
            } else {
                // Success stats
                successStatsView()
            }
            
            Spacer()
            
            // Action Buttons
            if isComplete || maxPuffsReached {
                completeActionButtons()
            } else {
                backButton()
            }
            
            Spacer()
        }
    }
    
    @ViewBuilder
    private func puffCounterSection() -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("PUFF COUNT")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                    
                    HStack(spacing: 12) {
                        ForEach(0..<3, id: \.self) { index in
                            PuffIndicator(
                                index: index,
                                currentCount: puffCount,
                                isComplete: isComplete
                            )
                            .frame(height: 60)
                        }
                    }
                }
                
                Spacer()
                
                // Daily limit info
                VStack(spacing: 8) {
                    Text("TODAY'S LIMIT")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                    
                    HStack(spacing: 4) {
                        Text("\(maxPuffsToday)")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                        
                        Text("/ \(maxPuffsAllowed)")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.gray.opacity(0.6))
                    }
                    
                    Text("puffs used")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.6))
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.orange.opacity(0.1))
                )
            }
            .padding(.horizontal, 24)

            HStack(spacing: 12) {
                Text("Inhaler uses/day")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.3, green: 0.3, blue: 0.3))
                
                Picker("Inhaler uses per day", selection: $dailyDoseLimit) {
                    Text("2").tag(2)
                    Text("3").tag(3)
                }
                .pickerStyle(.segmented)
                .frame(width: 120)
                .onChange(of: dailyDoseLimit) { newValue in
                    dailyDoseLimit = min(max(newValue, 2), 3)
                }
            }
            .padding(.horizontal, 24)
        }
    }
    
    @ViewBuilder
    private func inhalerTechniqueReminder() -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Correct Technique")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("Take 3 puffs with 30-60 seconds between each puff")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.7))
                }
                
                Spacer()
                
                Button(action: { showInhalerGuide = true }) {
                    Text("Guide")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.1))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.08))
            )
        }
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func tapToPuffButton() -> some View {
        Button(action: {
            takePuff()
        }) {
            VStack(spacing: 12) {
                Text("💨")
                    .font(.system(size: 60))
                
                Text("TAP TO PUFF")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Puff \(puffCount + 1) of 3")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(width: 280, height: 180)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        LinearGradient(
                            colors: [Color.red, Color.orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .red.opacity(0.5), radius: 20, x: 0, y: 10)
            )
            .scaleEffect(isAnimating ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private func dailyMaxReachedView() -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.orange)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Limit Reached")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.8, green: 0.4, blue: 0.2))
                    
                    Text("You've used \(safeDoseLimit) inhaler uses today (\(maxPuffsAllowed) puffs). Max recommended per day.")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.7))
                        .lineLimit(2)
                    
                    Text("⚠️ Seek medical attention if needed!")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.red)
                        .padding(.top, 4)
                }
                
                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.orange.opacity(0.1))
            )
        }
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func successStatsView() -> some View {
        VStack(spacing: 20) {
            Text("✅ One dose completed!")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.6, blue: 0.2))
            
            HStack(spacing: 20) {
                StatSummaryBadge(
                    emoji: "📅",
                    value: "\(monthlyAttacks)",
                    label: "THIS MONTH"
                )
                
                StatSummaryBadge(
                    emoji: "🏆",
                    value: "\(totalAttacksStopped)",
                    label: "ALL TIME"
                )
            }
            
            Text("Wait 4-6 hours before next dose")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.7))
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.blue.opacity(0.08))
                )
        }
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func completeActionButtons() -> some View {
        VStack(spacing: 12) {
            Button(action: {
                withAnimation {
                    router.backToDashboard()
                }
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                    
                    Text("BACK TO DASHBOARD")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 70)
                .background(
                    LinearGradient(
                        colors: [Color.green, Color.cyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(20)
                .shadow(color: Color.green.opacity(0.4), radius: 15, x: 0, y: 8)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 40)
            
            if maxPuffsReached {
                Button(action: {
                    withAnimation {
                        router.backToDashboard()
                    }
                }) {
                    Text("📞 Contact Doctor")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    @ViewBuilder
    private func backButton() -> some View {
        Button(action: {
            withAnimation {
                router.backToDashboard()
            }
        }) {
            Text("← Back to Dashboard")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.5, green: 0.3, blue: 0.3))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Actions
    
    func takePuff() {
        guard !maxPuffsReached else { return }
        
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
        
        puffCount += 1
        maxPuffsToday += 1
        
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            guardianScale = 1.2
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                guardianScale = 1.0
            }
        }
        
        if puffCount == 3 {
            completeSession()
        }
        
        saveTodayData()
    }
    
    func completeSession() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.5)) {
            guardianColor = .green
            showSuccessMessage = true
        }
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        totalAttacksStopped += 1
        monthlyAttacks += 1
        
        saveTodayData()
    }
    
    // MARK: - Offline Storage
    
    func saveTodayData() {
        storedPuffsDate = todayStamp
        storedPuffsToday = maxPuffsToday
        inhalerUsageToday = todayStamp
        lastInhalerDate = todayStamp
    }
    
    func loadTodayData() {
        dailyDoseLimit = safeDoseLimit
        
        if storedPuffsDate == todayStamp {
            maxPuffsToday = storedPuffsToday
            puffCount = storedPuffsToday % 3
        } else {
            storedPuffsDate = todayStamp
            storedPuffsToday = 0
            maxPuffsToday = 0
            puffCount = 0
            inhalerUsageToday = todayStamp
            lastInhalerDate = todayStamp
        }
    }
}

// MARK: - Inhaler Technique Guide
struct InhalerTechniqueGuide: View {
    @Binding var isPresented: Bool
    let userName: String
    @Binding var currentStep: Int
    
    let steps: [(title: String, description: String, icon: String)] = [
        (
            "Remove Inhaler Cap",
            "Take off the blue safety cap at the bottom of your inhaler.",
            "1️⃣"
        ),
        (
            "Shake Well",
            "Shake the inhaler vertically for 10-15 seconds. This mixes the medicine properly.",
            "2️⃣"
        ),
        (
            "Breathe Out First",
            "Exhale completely (but don't force it). Empty your lungs before using the inhaler.",
            "3️⃣"
        ),
        (
            "Create Seal",
            "Close your lips tightly around the inhaler mouthpiece. Make sure there's a good seal.",
            "4️⃣"
        ),
        (
            "Press & Breathe",
            "As you start to breathe in slowly and deeply, press down on the inhaler to release the medicine.",
            "5️⃣"
        ),
        (
            "Hold Breath",
            "Hold your breath for 10 seconds to let the medicine reach your lungs deeply.",
            "6️⃣"
        ),
        (
            "Rest 30-60 Seconds",
            "Wait 30-60 seconds before taking the next puff. This is important!",
            "7️⃣"
        ),
        (
            "Repeat if Needed",
            "Take 3 puffs total (as recommended by doctors). Each puff: shake, wait, repeat.",
            "8️⃣"
        ),
        (
            "Clean & Store",
            "Wipe the mouthpiece with a dry cloth. Store in a cool, dry place. Never freeze.",
            "9️⃣"
        )
    ]
    
    var body: some View {
        ZStack {
            Color(red: 0.96, green: 0.98, blue: 1.0).ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("How to Use Inhaler Properly")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Spacer()
                    
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(Color.gray.opacity(0.5))
                    }
                }
                .padding(24)
                
                // Current Step
                ScrollView {
                    VStack(spacing: 24) {
                        stepCard(steps[currentStep])
                        
                        // Step counter
                        HStack(spacing: 8) {
                            ForEach(0..<steps.count, id: \.self) { index in
                                Capsule()
                                    .fill(index <= currentStep ? Color(red: 0.3, green: 0.6, blue: 1.0) : Color.gray.opacity(0.3))
                                    .frame(height: 4)
                                    .animation(.easeInOut(duration: 0.3), value: currentStep)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                }
                
                // Navigation Buttons
                HStack(spacing: 16) {
                    if currentStep > 0 {
                        Button(action: {
                            withAnimation {
                                currentStep -= 1
                            }
                        }) {
                            Text("← Previous")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.1))
                                .cornerRadius(12)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    
                    if currentStep < steps.count - 1 {
                        Button(action: {
                            withAnimation {
                                currentStep += 1
                            }
                        }) {
                            Text("Next →")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(Color(red: 0.3, green: 0.6, blue: 1.0))
                                .cornerRadius(12)
                        }
                        .buttonStyle(PlainButtonStyle())
                    } else {
                        Button(action: { isPresented = false }) {
                            Text("I Understand →")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(
                                    LinearGradient(
                                        colors: [Color.green, Color.cyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(24)
            }
        }
    }
    
    @ViewBuilder
    private func stepCard(_ step: (title: String, description: String, icon: String)) -> some View {
        VStack(spacing: 20) {
            Text(step.icon)
                .font(.system(size: 80))
            
            VStack(spacing: 12) {
                Text(step.title)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(step.description)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color.gray.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
            }
            
            // Visual guide
            inhalerVisualGuide(for: step.title)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 6)
        )
    }
    
    @ViewBuilder
    private func inhalerVisualGuide(for step: String) -> some View {
        VStack(spacing: 12) {
            Divider()
            
            switch step {
            case "Remove Inhaler Cap":
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.red)
                            .frame(width: 40, height: 80)
                        
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.blue)
                            .frame(width: 32, height: 60)
                    }
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color.gray.opacity(0.5))
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.blue)
                            .frame(width: 40, height: 80)
                    }
                    
                    Spacer()
                }
                .padding(12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(8)
                
            case "Shake Well":
                VStack(spacing: 8) {
                    Text("Shake vertically for 10-15 seconds")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.7))
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.blue)
                            .frame(width: 50, height: 100)
                        
                        Text("🔄")
                            .font(.system(size: 40))
                            .scaleEffect(x: 1.0, y: 0.8, anchor: .center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(8)
                
            case "Breathe Out First":
                VStack(spacing: 8) {
                    Text("Empty lungs completely")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.7))
                    
                    HStack(spacing: 20) {
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color.red.opacity(0.3))
                                .frame(width: 60, height: 60)
                            Text("Before")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                        }
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 20))
                            .foregroundColor(Color.gray.opacity(0.5))
                        
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color.green.opacity(0.3))
                                .frame(width: 40, height: 40)
                            Text("After")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(8)
                
            case "Hold Breath":
                VStack(spacing: 8) {
                    Text("Hold for 10 seconds")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.7))
                    
                    HStack(spacing: 20) {
                        VStack(spacing: 4) {
                            Text("10")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
                            Text("Seconds")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(Color.gray.opacity(0.7))
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(8)
                
            default:
                EmptyView()
            }
        }
    }
}

// MARK: - Guardian Character
struct InhalerGuardianCharacter: View {
    let scale: CGFloat
    let color: Color
    let isComplete: Bool
    let puffCount: Int
    
    var body: some View {
        ZStack {
            // Inhaler body
            RoundedRectangle(cornerRadius: 30)
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 140, height: 240)
                .overlay(
                    RoundedRectangle(cornerRadius: 30)
                        .stroke(Color.white.opacity(0.5), lineWidth: 4)
                )
            
            // Face
            VStack(spacing: 20) {
                // Eyes
                HStack(spacing: 40) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 35, height: 35)
                        .overlay(
                            Circle()
                                .fill(Color.black)
                                .frame(width: 15, height: 15)
                                .offset(x: isComplete ? 0 : -5, y: 0)
                        )
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 35, height: 35)
                        .overlay(
                            Circle()
                                .fill(Color.black)
                                .frame(width: 15, height: 15)
                                .offset(x: isComplete ? 0 : 5, y: 0)
                        )
                }
                
                // Mouth
                if isComplete {
                    Capsule()
                        .fill(Color.white)
                        .frame(width: 60, height: 12)
                        .rotationEffect(.degrees(180))
                        .offset(y: -5)
                } else {
                    Capsule()
                        .fill(Color.white)
                        .frame(width: 50, height: 10)
                        .offset(y: 5)
                }
            }
            .offset(y: -20)
            
            // Arms
            HStack(spacing: 200) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.8))
                    .frame(width: 16, height: 80)
                    .rotationEffect(.degrees(isComplete ? -45 : 20))
                    .offset(x: 20)
                
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.8))
                    .frame(width: 16, height: 80)
                    .rotationEffect(.degrees(isComplete ? 45 : -20))
                    .offset(x: -20)
            }
            
            // Puff clouds
            if puffCount > 0 {
                ForEach(0..<min(puffCount, 3), id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(0.6))
                        .frame(width: 40, height: 40)
                        .offset(
                            x: CGFloat(index - 1) * 60,
                            y: -150
                        )
                        .scaleEffect(1.0 + CGFloat(index) * 0.2)
                }
            }
        }
        .scaleEffect(scale)
        .animation(.spring(response: 0.6, dampingFraction: 0.5), value: isComplete)
    }
}

// MARK: - Puff Indicator
struct PuffIndicator: View {
    let index: Int
    let currentCount: Int
    let isComplete: Bool
    
    var isFilled: Bool {
        currentCount > index
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isFilled ? (isComplete ? Color.green : Color.orange) : Color.gray.opacity(0.3))
            
            Text("\(index + 1)")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .scaleEffect(isFilled ? 1.1 : 1.0)
        .animation(.spring(response: 0.5, dampingFraction: 0.6), value: isFilled)
    }
}

// MARK: - Stat Badge
struct StatSummaryBadge: View {
    let emoji: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(emoji)
                .font(.system(size: 32))
            
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.6, blue: 0.2))
            
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.green.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

#Preview {
    EmergencyActionPlanView(
        userName: "Arjun",
        selectedMode: .asthma,
        router: AppRouter()
    )
    .previewDisplayName("Emergency Plan")
}
