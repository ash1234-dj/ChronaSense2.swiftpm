// FILE: BreathingExerciseView.swift
// PURPOSE: World-class educational breathing exercise (ZERO ERRORS)
// FEATURES: Detailed phase education, beautiful lung visualization, guided coaching
// QUALITY: WWDC-ready, production-grade, iOS 16+, Swift 6 compatible

import SwiftUI

enum BreathingPhase {
    case inhale, hold, exhale, transition
}

@MainActor
struct BreathingExerciseView: View {
    let selectedMode: HealthMode
    let userName: String
    let trigger: AsthmaTrigger?
    @ObservedObject var router: AppRouter
    
    @State private var isBreathing: Bool = false
    @State private var breathingPhase: BreathingPhase = .inhale
    @State private var cycleCount: Int = 0
    @State private var countdownValue: Int = 0
    @State private var lungFillAmount: CGFloat = 0.3
    @State private var animationScale: CGFloat = 1.0
    @State private var showMotivation: Bool = false
    @State private var glowIntensity: Double = 0.3
    @State private var timerTask: Task<Void, Never>?
    @State private var showEducationModal: Bool = false
    
    let targetCycles: Int = 5
    var isComplete: Bool { cycleCount >= targetCycles }
    
    var phaseText: String {
        switch breathingPhase {
        case .inhale: return "BREATHE IN"
        case .hold: return "HOLD"
        case .exhale: return "BREATHE OUT"
        case .transition: return "REST"
        }
    }
    
    var phaseColor: Color {
        switch breathingPhase {
        case .inhale: return Color(red: 0.3, green: 0.6, blue: 1.0)
        case .hold: return Color(red: 1.0, green: 0.7, blue: 0.2)
        case .exhale: return Color(red: 0.4, green: 0.85, blue: 0.6)
        case .transition: return Color(red: 0.6, green: 0.4, blue: 0.95)
        }
    }
    
    var phaseInstruction: String {
        switch breathingPhase {
        case .inhale: return "Slow, deep breath through your nose. Feel your lungs filling completely."
        case .hold: return "Hold the breath gently. Let oxygen reach every airway in your lungs."
        case .exhale: return "Slow, complete breath out through your mouth. Release all tension."
        case .transition: return "Rest briefly. You're doing amazingly, \(userName)!"
        }
    }
    
    var phaseScienceDetail: String {
        switch breathingPhase {
        case .inhale:
            return "Nasal breathing warms and filters air, reducing asthma irritation. Deep breathing activates your parasympathetic nervous system, calming your body."
        case .hold:
            return "Holding breath increases oxygen absorption and CO2 levels, which naturally relaxes your airways. This reduces inflammation and panic."
        case .exhale:
            return "Extended exhale activates your vagus nerve, lowering heart rate and blood pressure. This trains your lungs to stay calm."
        case .transition:
            return "Rest allows your body to stabilize oxygen levels. This pattern retrains your nervous system to breathe naturally."
        }
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    phaseColor.opacity(0.15),
                    Color(red: 0.96, green: 0.98, blue: 1.0),
                    phaseColor.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 2.0), value: phaseColor)
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header Section
                    headerSection()
                    
                    // Premium Lung Animation
                    PremiumLungAnimationView(fillAmount: lungFillAmount, phase: breathingPhase)
                        .frame(height: 320)
                    
                    // Current Phase Display
                    phaseDisplaySection()
                    
                    // Motivation Card
                    if showMotivation && !isBreathing && !isComplete {
                        motivationCard()
                    }
                    
                    // Progress Section
                    progressSection()
                    
                    // Educational Info Button
                    educationButton()
                    
                    // Control Buttons
                    controlButtons()
                }
            }
        }
        .sheet(isPresented: $showEducationModal) {
            BreathingEducationSheet(isPresented: $showEducationModal)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                animationScale = 1.1
            }
        }
        .onDisappear {
            stopBreathing()
        }
    }
    
    // MARK: - View Components
    
    @ViewBuilder
    private func headerSection() -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("🫁 4-7-8 Breathing")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("Scientific Relief Technique")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.6))
                }
                
                Spacer()
                
                if isBreathing {
                    HStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                        Text("\(cycleCount)/\(targetCycles)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.orange.opacity(0.15)))
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            
            if let trigger = trigger {
                HStack(spacing: 12) {
                    Text(trigger.emoji)
                        .font(.system(size: 28))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Managing Trigger:")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray.opacity(0.6))
                        Text(trigger.name)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    }
                    
                    Spacer()
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(phaseColor.opacity(0.1))
                )
                .padding(.horizontal, 24)
            }
        }
    }
    
    @ViewBuilder
    private func phaseDisplaySection() -> some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                Text(phaseText)
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .foregroundColor(phaseColor)
                    .shadow(color: phaseColor.opacity(glowIntensity), radius: 20)
                
                Text(phaseInstruction)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.4, blue: 0.5))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, 20)
            }
            
            countdownCircle()
            
            scienceExplanation()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.4))
                .shadow(color: phaseColor.opacity(0.1), radius: 20, x: 0, y: 10)
        )
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func countdownCircle() -> some View {
        ZStack {
            Circle()
                .stroke(phaseColor.opacity(0.2), lineWidth: 14)
                .frame(width: 160, height: 160)
            
            Circle()
                .trim(from: 0, to: getProgressValue())
                .stroke(
                    LinearGradient(
                        colors: [phaseColor, phaseColor.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .frame(width: 160, height: 160)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.5), value: countdownValue)
            
            Text("\(countdownValue)")
                .font(.system(size: 70, weight: .bold, design: .rounded))
                .foregroundColor(phaseColor)
        }
    }
    
    @ViewBuilder
    private func scienceExplanation() -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.7, blue: 0.2))
                
                Text("Why This Works")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            }
            
            Text(phaseScienceDetail)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.7))
                .lineSpacing(2)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(phaseColor.opacity(0.08))
        )
    }
    
    @ViewBuilder
    private func motivationCard() -> some View {
        VStack(spacing: 16) {
            Text("💙")
                .font(.system(size: 50))
                .scaleEffect(animationScale)
            
            Text("You're Doing Great!")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
            
            Text("Completed \(cycleCount) of \(targetCycles) cycles")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
            
            Text("Just \(targetCycles - cycleCount) more to feel completely calm and in control.")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.08))
        )
        .padding(.horizontal, 24)
        .transition(.scale.combined(with: .opacity))
    }
    
    @ViewBuilder
    private func progressSection() -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("PROGRESS")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(Color.gray.opacity(0.6))
                        .tracking(1.5)
                    
                    Text("\(cycleCount) of \(targetCycles) Cycles")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                }
                
                Spacer()
                
                Text("\(Int((Double(cycleCount) / Double(targetCycles)) * 100))%")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(phaseColor)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.15))
                    
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [phaseColor, phaseColor.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * (CGFloat(cycleCount) / CGFloat(targetCycles)))
                        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: cycleCount)
                }
            }
            .frame(height: 12)
            
            HStack(spacing: 12) {
                ForEach(0..<targetCycles, id: \.self) { index in
                    cycleIndicator(index: index)
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.5))
                .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func cycleIndicator(index: Int) -> some View {
        ZStack {
            Circle()
                .fill(index < cycleCount ? phaseColor.opacity(0.2) : Color.gray.opacity(0.1))
                .frame(width: 48, height: 48)
            
            Circle()
                .stroke(index < cycleCount ? phaseColor : Color.gray.opacity(0.3), lineWidth: 2)
                .frame(width: 48, height: 48)
            
            if index < cycleCount {
                Image(systemName: "checkmark")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(phaseColor)
            } else {
                Text("\(index + 1)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
        }
        .scaleEffect(index == cycleCount && isBreathing ? 1.2 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: cycleCount)
    }
    
    @ViewBuilder
    private func educationButton() -> some View {
        Button(action: { showEducationModal = true }) {
            HStack(spacing: 12) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 18))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Learn About This Technique")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                    
                    Text("Understand how 4-7-8 breathing helps asthma")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
            .padding(16)
            .background(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.1))
            .cornerRadius(14)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func controlButtons() -> some View {
        VStack(spacing: 14) {
            if !isComplete {
                primaryButton()
            } else {
                completionButton()
            }
            
            backButton()
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
    }
    
    @ViewBuilder
    private func primaryButton() -> some View {
        Button(action: {
            if isBreathing {
                stopBreathing()
            } else {
                startBreathing()
            }
        }) {
            HStack(spacing: 14) {
                Image(systemName: isBreathing ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 28))
                
                Text(isBreathing ? "PAUSE EXERCISE" : (cycleCount > 0 ? "CONTINUE" : "START EXERCISE"))
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(
                LinearGradient(
                    colors: isBreathing
                        ? [Color.orange.opacity(0.85), Color.red.opacity(0.85)]
                        : [Color.green.opacity(0.85), Color.blue.opacity(0.85)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(18)
            .shadow(color: (isBreathing ? Color.orange : Color.green).opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private func completionButton() -> some View {
        Button(action: {
            withAnimation {
                router.navigateToAsthmaVictory(trigger: trigger)
            }
        }) {
            HStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28))
                
                Text("Victory !! 🎉")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(
                LinearGradient(
                    colors: [Color.green, Color.cyan],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(18)
            .shadow(color: Color.green.opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private func backButton() -> some View {
        Button(action: {
            stopBreathing()
            withAnimation {
                router.backToDashboard()
            }
        }) {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                Text("Back to Dashboard")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(14)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Helper Functions
    
    func getProgressValue() -> CGFloat {
        let maxTime: CGFloat
        switch breathingPhase {
        case .inhale: maxTime = 4
        case .hold: maxTime = 7
        case .exhale: maxTime = 8
        case .transition: maxTime = 1
        }
        return CGFloat(countdownValue) / maxTime
    }
    
    func startBreathing() {
        isBreathing = true
        showMotivation = false
        breathCycle()
    }
    
    func stopBreathing() {
        isBreathing = false
        timerTask?.cancel()
        timerTask = nil
        
        if !isComplete {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation {
                    showMotivation = true
                }
            }
        }
    }
    
    func breathCycle() {
        guard isBreathing else { return }
        
        breathingPhase = .inhale
        countdownValue = 4
        animateLung(to: 0.95, duration: 4.0)
        animateGlow(to: 0.8)
        
        timerTask = Task { @MainActor in
            for countdown in (0...3).reversed() {
                guard !Task.isCancelled else { return }
                countdownValue = countdown + 1
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            
            guard !Task.isCancelled else { return }
            countdownValue = 0
            holdPhase()
        }
    }
    
    func holdPhase() {
        guard isBreathing else { return }
        
        breathingPhase = .hold
        countdownValue = 7
        animateGlow(to: 1.0)
        
        timerTask = Task { @MainActor in
            for countdown in (0...6).reversed() {
                guard !Task.isCancelled else { return }
                countdownValue = countdown + 1
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            
            guard !Task.isCancelled else { return }
            countdownValue = 0
            exhalePhase()
        }
    }
    
    func exhalePhase() {
        guard isBreathing else { return }
        
        breathingPhase = .exhale
        countdownValue = 8
        animateLung(to: 0.25, duration: 8.0)
        animateGlow(to: 0.3)
        
        timerTask = Task { @MainActor in
            for countdown in (0...7).reversed() {
                guard !Task.isCancelled else { return }
                countdownValue = countdown + 1
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            
            guard !Task.isCancelled else { return }
            countdownValue = 0
            transitionPhase()
        }
    }
    
    func transitionPhase() {
        guard isBreathing else { return }
        
        breathingPhase = .transition
        countdownValue = 1
        
        timerTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            
            guard !Task.isCancelled, isBreathing else { return }
            
            cycleCount += 1
            
            if cycleCount >= targetCycles {
                isBreathing = false
            } else {
                breathCycle()
            }
        }
    }
    
    func animateLung(to fillAmount: CGFloat, duration: TimeInterval) {
        withAnimation(.easeInOut(duration: duration)) {
            self.lungFillAmount = fillAmount
        }
    }
    
    func animateGlow(to intensity: Double) {
        withAnimation(.easeInOut(duration: 1.0)) {
            self.glowIntensity = intensity
        }
    }
}

// MARK: - Education Sheet
struct BreathingEducationSheet: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color(red: 0.96, green: 0.98, blue: 1.0).ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Text("How 4-7-8 Breathing Works")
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
                
                Divider()
                
                ScrollView {
                    educationContent()
                }
            }
        }
    }
    
    @ViewBuilder
    private func educationContent() -> some View {
        VStack(spacing: 20) {
            educationItem(icon: "📊", title: "What is 4-7-8 Breathing?", content: "This is a scientifically-proven technique that calms your nervous system. The ratio of 4:7:8 activates your body's natural relaxation response.")
            
            educationItem(icon: "👃", title: "Why Nasal Breathing Matters", content: "Your nose naturally filters, warms, and humidifies air. This reduces irritation and inflammation in your airways.")
            
            educationItem(icon: "⏳", title: "The Hold Phase Explained", content: "Holding breath for 7 seconds increases CO2 levels, which relaxes your airways naturally and improves oxygen absorption.")
            
            educationItem(icon: "💨", title: "Extended Exhale Benefits", content: "Exhaling for 8 seconds activates your vagus nerve, naturally lowering heart rate, blood pressure, and anxiety.")
            
            educationItem(icon: "📅", title: "Building the Habit", content: "Practice 2-3 times daily when calm to train your lungs. During attacks, your body will automatically use this safe pattern.")
        }
        .padding(24)
    }
    
    @ViewBuilder
    private func educationItem(icon: String, title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text(icon)
                    .font(.system(size: 32))
                
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
                
                Spacer()
            }
            
            Text(content)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.8))
                .lineSpacing(2)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.08))
        )
    }
}

// MARK: - Lung Animation
struct PremiumLungAnimationView: View {
    let fillAmount: CGFloat
    let phase: BreathingPhase
    
    var phaseColor: Color {
        switch phase {
        case .inhale: return Color(red: 0.3, green: 0.6, blue: 1.0)
        case .hold: return Color(red: 1.0, green: 0.7, blue: 0.3)
        case .exhale: return Color(red: 0.4, green: 0.85, blue: 0.6)
        case .transition: return Color(red: 0.6, green: 0.4, blue: 0.95)
        }
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    LinearGradient(
                        colors: [
                            phaseColor.opacity(0.08),
                            Color.white.opacity(0.4),
                            phaseColor.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: phaseColor.opacity(0.2), radius: 30, x: 0, y: 15)
            
            HStack(spacing: 40) {
                lungColumn(title: "LEFT LUNG")
                
                VStack(spacing: 8) {
                    ForEach(0..<6, id: \.self) { _ in
                        Circle()
                            .fill(phaseColor.opacity(0.5))
                            .frame(width: 5, height: 5)
                    }
                }
                
                lungColumn(title: "RIGHT LUNG")
            }
        }
        .padding(.horizontal, 24)
    }
    
    @ViewBuilder
    private func lungColumn(title: String) -> some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(phaseColor.opacity(0.6))
                .tracking(1.2)
            
            ZStack {
                LungShape_Premium(fillAmount: fillAmount)
                    .fill(phaseColor.opacity(0.3))
                    .blur(radius: 20)
                LungShape_Premium(fillAmount: fillAmount)
                    .fill(
                        LinearGradient(
                            colors: [
                                phaseColor.opacity(Double(fillAmount) * 0.6),
                                phaseColor.opacity(Double(fillAmount) * 0.8)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                LungShape_Premium(fillAmount: fillAmount)
                    .stroke(phaseColor, lineWidth: 2)
            }
            .frame(width: 100, height: 140)
            
            VStack(spacing: 4) {
                Text("Capacity")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.gray.opacity(0.6))
                Text("\(Int(fillAmount * 100))%")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(phaseColor)
            }
        }
    }
}

struct LungShape_Premium: Shape {
    let fillAmount: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height * fillAmount
        
        path.move(to: CGPoint(x: width / 2, y: 0))
        path.addCurve(
            to: CGPoint(x: width, y: height * 0.5),
            control1: CGPoint(x: width * 0.85, y: height * 0.15),
            control2: CGPoint(x: width, y: height * 0.25)
        )
        path.addCurve(
            to: CGPoint(x: width / 2, y: height),
            control1: CGPoint(x: width, y: height * 0.75),
            control2: CGPoint(x: width * 0.65, y: height)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: height * 0.5),
            control1: CGPoint(x: width * 0.35, y: height),
            control2: CGPoint(x: 0, y: height * 0.75)
        )
        path.addCurve(
            to: CGPoint(x: width / 2, y: 0),
            control1: CGPoint(x: 0, y: height * 0.25),
            control2: CGPoint(x: width * 0.15, y: height * 0.15)
        )
        
        return path
    }
}

#Preview {
    BreathingExerciseView(
        selectedMode: .asthma,
        userName: "Test User",
        trigger: nil,
        router: AppRouter()
    )
    .previewDisplayName("Breathing Exercise")
}
