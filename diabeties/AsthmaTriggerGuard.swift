import SwiftUI

@MainActor
struct AsthmaTriggerGuardView: View {
    @State private var selectedSeason: Season = .winter
    @State private var temperaturePreference: TemperatureExposure = .normal
    @State private var stressLevel: Int = 3
    @State private var showEmergencyMode: Bool = false
    @State private var showFoodChecker: Bool = false
    @State private var triggerLogs: [String] = []
    @State private var riskScore: Double = 0.3
    @State private var animateRisk: Bool = false
    
    @ObservedObject var router: AppRouter
    
    let triggers: [TriggerItem] = [
        TriggerItem(icon: "❄️", name: "Cold Air & Drinks", question1: "Did you have cold drinks today?", question2: "Were you exposed to cold air?", riskMultiplier: 0.3),
        TriggerItem(icon: "🍋", name: "Sour & Citrus Foods", question1: "Did you consume citrus or acidic foods?", question2: "Did you have lemon water?", riskMultiplier: 0.25),
        TriggerItem(icon: "🧂", name: "Preservatives & Additives", question1: "Did you eat processed foods?", question2: "Did you consume food with additives?", riskMultiplier: 0.2),
        TriggerItem(icon: "💨", name: "Dust & Smoke", question1: "Were you exposed to dust?", question2: "Were you near smoke?", riskMultiplier: 0.25),
        TriggerItem(icon: "😟", name: "Stress Level", question1: "Feeling stressed today?", question2: "Any anxiety or tension?", riskMultiplier: 0.15),
        TriggerItem(icon: "🏃", name: "Exercise & Activity", question1: "Did you do intense exercise?", question2: "Any strenuous activity?", riskMultiplier: 0.2)
    ]
    
    var calculatedRisk: GuardRiskLevel {
        if riskScore > 0.7 { return .high }
        else if riskScore > 0.4 { return .moderate }
        else { return .safe }
    }
    
    var riskColor: Color {
        switch calculatedRisk {
        case .high: return Color.red
        case .moderate: return Color.orange
        case .safe: return Color.green
        }
    }
    
    var riskText: String {
        switch calculatedRisk {
        case .high: return "High Risk - Be Careful"
        case .moderate: return "Moderate Risk - Stay Alert"
        case .safe: return "Safe - Good Day"
        }
    }
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.05), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🛡️ Asthma Trigger Guard")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        
                        Text("Offline Smart Assistant")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Button(action: { showEmergencyMode = true }) {
                        VStack(spacing: 4) {
                            Text("🫁")
                                .font(.system(size: 24))
                            Text("Emergency")
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(width: 70, height: 70)
                        .background(Color.red.opacity(0.85))
                        .cornerRadius(16)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
                
                ScrollView {
                    VStack(spacing: 20) {
                        SeasonSelectorView(selectedSeason: $selectedSeason)
                        RiskScoreCardView(riskScore: $riskScore, riskColor: riskColor, riskText: riskText, calculatedRisk: calculatedRisk, animateRisk: animateRisk)
                        TemperatureSelectorView(temperaturePreference: $temperaturePreference) { updateRisk() }
                        
                        VStack(spacing: 12) {
                            ForEach(triggers.indices, id: \.self) { index in
                                ExpandableTriggerCardView(trigger: triggers[index], onResponse: { hasExposure in
                                    if hasExposure {
                                        triggerLogs.append(triggers[index].name)
                                    }
                                    updateRisk()
                                })
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        FoodSafetyCheckerView(isPresented: $showFoodChecker).padding(.horizontal, 24)
                        LogExposureButtonView(triggerLogs: $triggerLogs) { updateRisk() }.padding(.horizontal, 24)
                        DailyInsightView(triggerLogs: triggerLogs, selectedSeason: selectedSeason).padding(.horizontal, 24)
                        
                        Button(action: { router.backToDashboard() }) {
                            HStack(spacing: 12) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Back to Dashboard")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.1))
                            .cornerRadius(12)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                    }
                    .padding(.vertical, 20)
                }
            }
        }
        .sheet(isPresented: $showEmergencyMode) {
            EmergencyModeView(isPresented: $showEmergencyMode)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6)) {
                animateRisk = true
            }
            updateRisk()
        }
    }
    
    private func updateRisk() {
        var score: Double = 0.2
        if selectedSeason == .winter { score += 0.2 }
        else if selectedSeason == .rainy { score += 0.1 }
        if temperaturePreference == .cold { score += 0.15 }
        score += Double(stressLevel) * 0.02
        score += Double(triggerLogs.count) * 0.08
        withAnimation(.easeInOut(duration: 0.6)) {
            riskScore = min(score, 0.95)
        }
    }
}

// MARK: - Season Selector
struct SeasonSelectorView: View {
    @Binding var selectedSeason: Season
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current Season")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            
            HStack(spacing: 12) {
                ForEach(Season.allCases, id: \.self) { season in
                    Button(action: { withAnimation { selectedSeason = season } }) {
                        HStack(spacing: 8) {
                            Text(season.icon).font(.system(size: 18))
                            Text(season.rawValue).font(.system(size: 12, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(selectedSeason == season ? .white : Color.gray.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(selectedSeason == season ? Color(red: 0.3, green: 0.6, blue: 1.0) : Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Risk Score Card
struct RiskScoreCardView: View {
    @Binding var riskScore: Double
    let riskColor: Color
    let riskText: String
    let calculatedRisk: GuardRiskLevel
    let animateRisk: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your Risk Today").font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundColor(Color.gray.opacity(0.7))
                    Text(riskText).font(.system(size: 24, weight: .bold, design: .rounded)).foregroundColor(riskColor)
                }
                Spacer()
                ZStack {
                    Circle().stroke(Color.gray.opacity(0.15), lineWidth: 10).frame(width: 90, height: 90)
                    Circle().trim(from: 0, to: riskScore).stroke(LinearGradient(colors: [riskColor, riskColor.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing), style: StrokeStyle(lineWidth: 10, lineCap: .round)).frame(width: 90, height: 90).rotationEffect(.degrees(-90)).animation(.easeInOut(duration: 0.8), value: riskScore)
                    Text("\(Int(riskScore * 100))").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundColor(riskColor)
                }
            }
        }
        .padding(24)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color.white).shadow(color: riskColor.opacity(0.2), radius: 16, x: 0, y: 8))
        .padding(.horizontal, 24)
    }
}

// MARK: - Temperature Selector
struct TemperatureSelectorView: View {
    @Binding var temperaturePreference: TemperatureExposure
    let onUpdate: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Temperature Exposure Today").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            HStack(spacing: 12) {
                ForEach(TemperatureExposure.allCases, id: \.self) { temp in
                    Button(action: { withAnimation { temperaturePreference = temp }; onUpdate() }) {
                        HStack(spacing: 8) {
                            Text(temp.icon).font(.system(size: 18))
                            Text(temp.rawValue).font(.system(size: 12, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(temperaturePreference == temp ? .white : Color.gray.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(temperaturePreference == temp ? Color(red: 0.3, green: 0.6, blue: 1.0) : Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Expandable Trigger Card
struct ExpandableTriggerCardView: View {
    let trigger: TriggerItem
    let onResponse: (Bool) -> Void
    @State private var isExpanded: Bool = false
    @State private var answer1: Bool?
    @State private var answer2: Bool?
    
    var hasRisk: Bool { (answer1 ?? false) || (answer2 ?? false) }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                Text(trigger.icon).font(.system(size: 32))
                VStack(alignment: .leading, spacing: 4) {
                    Text(trigger.name).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                }
                Spacer()
                if hasRisk {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill").font(.system(size: 14))
                        Text("Risk").font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.red)
                }
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down").font(.system(size: 12, weight: .semibold)).foregroundColor(Color.gray.opacity(0.5))
            }
            .padding(16)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }
            
            if isExpanded {
                Divider().padding(.horizontal, 16)
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(trigger.question1).font(.system(size: 13, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        HStack(spacing: 12) {
                            Button(action: { withAnimation { answer1 = true; onResponse(true) } }) {
                                Text("Yes").font(.system(size: 13, weight: .semibold, design: .rounded)).frame(maxWidth: .infinity).frame(height: 36).foregroundColor(.white).background(answer1 == true ? Color.red : Color.gray.opacity(0.2)).cornerRadius(8)
                            }
                            .buttonStyle(PlainButtonStyle())
                            Button(action: { withAnimation { answer1 = false } }) {
                                Text("No").font(.system(size: 13, weight: .semibold, design: .rounded)).frame(maxWidth: .infinity).frame(height: 36).foregroundColor(.white).background(answer1 == false ? Color.green : Color.gray.opacity(0.2)).cornerRadius(8)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(trigger.question2).font(.system(size: 13, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        HStack(spacing: 12) {
                            Button(action: { withAnimation { answer2 = true; onResponse(true) } }) {
                                Text("Yes").font(.system(size: 13, weight: .semibold, design: .rounded)).frame(maxWidth: .infinity).frame(height: 36).foregroundColor(.white).background(answer2 == true ? Color.red : Color.gray.opacity(0.2)).cornerRadius(8)
                            }
                            .buttonStyle(PlainButtonStyle())
                            Button(action: { withAnimation { answer2 = false } }) {
                                Text("No").font(.system(size: 13, weight: .semibold, design: .rounded)).frame(maxWidth: .infinity).frame(height: 36).foregroundColor(.white).background(answer2 == false ? Color.green : Color.gray.opacity(0.2)).cornerRadius(8)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    if hasRisk {
                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 13)).foregroundColor(.orange)
                                Text("\(trigger.name) increases your asthma risk today.").font(.system(size: 13, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.8, green: 0.3, blue: 0.2))
                            }
                        }
                        .padding(12)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                .padding(16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white).shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4))
    }
}

// MARK: - Food Safety Checker
struct FoodSafetyCheckerView: View {
    @Binding var isPresented: Bool
    let safetyDatabase: [FoodSafety] = [
        FoodSafety(name: "Ice Cream", icon: "🍦", safety: .high),
        FoodSafety(name: "Lemon Juice", icon: "🍋", safety: .high),
        FoodSafety(name: "Warm Soup", icon: "🍲", safety: .safe),
        FoodSafety(name: "Cold Water", icon: "🥶", safety: .high),
        FoodSafety(name: "Warm Tea", icon: "☕", safety: .safe),
        FoodSafety(name: "Orange", icon: "🍊", safety: .moderate),
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: { isPresented.toggle() }) {
                HStack {
                    Text("🍎 Check if Food is Safe").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    Spacer()
                    Image(systemName: isPresented ? "chevron.up" : "chevron.down").font(.system(size: 12, weight: .semibold)).foregroundColor(Color.gray.opacity(0.5))
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())
            
            if isPresented {
                VStack(spacing: 8) {
                    ForEach(safetyDatabase, id: \.name) { food in
                        HStack(spacing: 12) {
                            Text(food.icon).font(.system(size: 20))
                            Text(food.name).font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: food.safety == .safe ? "checkmark.circle.fill" : "exclamationmark.circle.fill").font(.system(size: 12))
                                Text(food.safety.rawValue).font(.system(size: 12, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(food.safety == .safe ? .green : food.safety == .moderate ? .orange : .red)
                        }
                        .padding(12)
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(8)
                    }
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Log Exposure Button
struct LogExposureButtonView: View {
    @Binding var triggerLogs: [String]
    let onUpdate: () -> Void
    
    var body: some View {
        Button(action: {
            triggerLogs.append(Date().formatted(date: .abbreviated, time: .omitted))
            onUpdate()
        }) {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle.fill").font(.system(size: 16))
                Text("Log Today's Triggers").font(.system(size: 16, weight: .semibold, design: .rounded))

                
                
                
                Spacer()
                Text("\(triggerLogs.count)").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(.white).frame(width: 28, height: 28).background(Color(red: 0.3, green: 0.8, blue: 0.4)).cornerRadius(6)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(LinearGradient(colors: [Color(red: 0.3, green: 0.8, blue: 0.4), Color(red: 0.2, green: 0.7, blue: 0.3)], startPoint: .leading, endPoint: .trailing))
            .cornerRadius(16)
            .shadow(color: Color(red: 0.3, green: 0.8, blue: 0.4).opacity(0.3), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Daily Insight
struct DailyInsightView: View {
    let triggerLogs: [String]
    let selectedSeason: Season
    
    var insight: String {
        if selectedSeason == .winter {
            return "Winter increases your risk. Avoid cold air & drinks. Wear warm layers."
        } else if triggerLogs.count > 2 {
            return "You often feel symptoms after multiple trigger exposures. Try avoiding 2-3 triggers at a time."
        } else if triggerLogs.count > 0 {
            return "You're tracking your triggers well. Keep monitoring patterns to understand your asthma better."
        } else {
            return "Great day! No trigger exposure logged. Keep maintaining these healthy habits."
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill").font(.system(size: 16)).foregroundColor(Color(red: 1.0, green: 0.7, blue: 0.2))
                Text("Today's Insight").font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            }
            Text(insight).font(.system(size: 15, weight: .regular, design: .rounded)).foregroundColor(Color.gray.opacity(0.7)).lineSpacing(2)
        }
        .padding(16)
        .background(Color(red: 1.0, green: 0.7, blue: 0.2).opacity(0.1))
        .cornerRadius(16)
    }
}

// MARK: - Emergency Mode (FIXED - Using Task.sleep instead of Timer)
@MainActor
struct EmergencyModeView: View {
    @Binding var isPresented: Bool
    @State private var breathePhase: Int = 0
    @State private var breathingTask: Task<Void, Never>?
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.red.opacity(0.05), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                HStack {
                    Text("🫁 I Feel Breathless").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    Spacer()
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill").font(.system(size: 28)).foregroundColor(Color.gray.opacity(0.4))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 16) {
                            Text("Follow the breathing guide").font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundColor(Color.gray.opacity(0.7))
                            ZStack {
                                Circle().fill(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.1)).frame(width: 200, height: 200).scaleEffect(1 + CGFloat(breathePhase) * 0.3)
                                VStack(spacing: 8) {
                                    Text(breathePhase == 0 ? "BREATHE IN" : breathePhase == 1 ? "HOLD" : "BREATHE OUT").font(.system(size: 20, weight: .bold, design: .rounded)).foregroundColor(Color(red: 0.3, green: 0.6, blue: 1.0))
                                    Text(breathePhase == 0 ? "4 seconds" : breathePhase == 1 ? "7 seconds" : "8 seconds").font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundColor(Color.gray.opacity(0.6))
                                }
                            }
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(20)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Emergency Checklist").font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                            ForEach(["Take your rescue inhaler", "Sit upright and relax", "Breathe slowly and deeply", "Call 911 if not better in 15 min"], id: \.self) { step in
                                HStack(spacing: 12) {
                                    Image(systemName: "checkmark.circle").font(.system(size: 16, weight: .semibold)).foregroundColor(.red)
                                    Text(step).font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                                }
                            }
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(20)
                        Button(action: { isPresented = false }) {
                            Text("Back to Safety Mode").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 52).background(Color(red: 0.3, green: 0.8, blue: 0.4)).cornerRadius(16)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                }
            }
        }
        .onAppear {
            startBreathingAnimation()
        }
        .onDisappear {
            stopBreathingAnimation()
        }
    }
    
    private func startBreathingAnimation() {
        breathingTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                guard !Task.isCancelled else { break }
                withAnimation(.easeInOut(duration: 2)) {
                    breathePhase = (breathePhase + 1) % 3
                }
            }
        }
    }
    
    private func stopBreathingAnimation() {
        breathingTask?.cancel()
        breathingTask = nil
    }
}

// MARK: - Models
struct TriggerItem {
    let icon: String
    let name: String
    let question1: String
    let question2: String
    let riskMultiplier: Double
}

struct FoodSafety {
    let name: String
    let icon: String
    let safety: SafetyLevel
}

enum SafetyLevel: String {
    case safe = "Safe"
    case moderate = "Moderate"
    case high = "High Risk"
}

enum Season: String, CaseIterable {
    case winter = "Winter"
    case summer = "Summer"
    case rainy = "Rainy"
    
    var icon: String {
        switch self {
        case .winter: return "❄️"
        case .summer: return "☀️"
        case .rainy: return "🌧️"
        }
    }
}

enum TemperatureExposure: String, CaseIterable {
    case cold = "Cold"
    case normal = "Normal"
    case hot = "Hot"
    
    var icon: String {
        switch self {
        case .cold: return "🥶"
        case .normal: return "🌡️"
        case .hot: return "🔥"
        }
    }
}

enum GuardRiskLevel: String {
    case safe = "Safe"
    case moderate = "Moderate"
    case high = "High"
}

#Preview {
    AsthmaTriggerGuardView(router: AppRouter())
}
