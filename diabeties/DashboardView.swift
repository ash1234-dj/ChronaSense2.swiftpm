import SwiftUI
import Foundation
#if canImport(UIKit)
import UIKit
#endif

struct DashboardView: View {
    let selectedMode: HealthMode
    let userName: String
    let selectedFoods: [FoodItem]
    @ObservedObject var router: AppRouter
    
    @AppStorage("userGlucoseLevel") private var currentGlucose: Int = 0
    @AppStorage("userCarbs") private var carbsConsumed: Int = 0
    @AppStorage("userCarbGoal") private var carbGoal: Int = 150
    @AppStorage("userStreak") private var streak: Int = 0
    @AppStorage("previousGlucose") private var previousGlucose: Int = 0
    @AppStorage("userMood") private var userMood: Double = 0.5
    
    @State private var showGlucoseInput: Bool = false
    @State private var showCarbsInput: Bool = false
    @State private var showFoodDatabase: Bool = false
    @State private var selectedFoodForPreview: FoodDatabaseItem? = nil
    @State private var showCarbGoalEditor: Bool = false
    @State private var showPulseDetail: Bool = false
    @State private var showFoodSelection: Bool = false
    @State private var showRenameSheet: Bool = false
    @State private var renameDraft: String = ""
    @State private var mySelectedFoods: [FoodItem] = []
    @State private var selectedDashboardTab: Int = 0
    
    var carbsRemaining: Int {
        return max(0, carbGoal - carbsConsumed)
    }
    
    var glucoseStatus: GlucoseStatus {
        guard currentGlucose > 0 else { return .none }
        switch currentGlucose {
        case 70...140: return .safe
        case 141...180: return .caution
        default: return .alert
        }
    }
    
var body: some View {
    ZStack {
        LinearGradient(
            colors: [
                Color(red: 0.97, green: 0.98, blue: 1.0),
                Color(red: 0.98, green: 0.97, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()

        VStack(spacing: 0) {
            // HERO HEADER
            ZStack(alignment: .topTrailing) {
                LinearGradient(
                    colors: [
                        Color(red: 0.2, green: 0.5, blue: 0.9),
                        Color(red: 0.1, green: 0.4, blue: 0.8)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                Button(action: {
                    renameDraft = userName
                    showRenameSheet = true
                }) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white.opacity(0.95))
                        .padding(8)
                        .background(Circle().fill(Color.white.opacity(0.2)))
                }
                .padding(.top, 12)
                .padding(.trailing, 12)

                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your Health Journey")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                            .tracking(0.5)

                        Text("Welcome back, \(userName)")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Text("Today is an opportunity to make choices that matter")
                            .font(.system(size: 17, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                            .lineLimit(2)
                    }

                    Spacer()

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("DAY STREAK")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))

                            Text("\(streak)")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }

                        Spacer()

                        VStack(alignment: .leading, spacing: 6) {
                            Text("DAYS IN A ROW")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))

                            Text("You're committed 🔥")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.white)
                        }

                        Spacer()
                    }
                }
                .padding(30)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 280)

            TabView(selection: $selectedDashboardTab) {
                ScrollView {
                    VStack(spacing: 24) {
                        PulseOfTheDayCard(
                            glucoseLevel: currentGlucose,
                            glucoseStatus: glucoseStatus,
                            userMood: $userMood,
                            userName: userName,
                            onTap: { showPulseDetail = true },
                            onGlucoseEntry: { showGlucoseInput = true }
                        )
                        .padding(.horizontal, 30)
                        .padding(.top, 20)

                        EmpoweringStoryCard(glucoseLevel: currentGlucose)
                            .padding(.horizontal, 30)

                        Button(action: {
                            withAnimation {
                                router.backToIntro()
                            }
                        }) {
                            Text("← Back to Home")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                        }
                        .padding(.vertical, 30)
                    }
                }
                .tag(0)
                .tabItem {
                    Label("Daily Pulse", systemImage: "waveform.path.ecg")
                }

                ScrollView {
                    VStack(spacing: 24) {
                        CarbAndMealHelpersSection(
                            carbsConsumed: $carbsConsumed,
                            carbGoal: $carbGoal,
                            carbsRemaining: carbsRemaining,
                            onShowDatabase: { showFoodDatabase = true },
                            onEditGoal: { showCarbGoalEditor = true }
                        )
                        .padding(.horizontal, 30)
                        .padding(.top, 20)

                        Button(action: {
                            withAnimation {
                                router.backToIntro()
                            }
                        }) {
                            Text("← Back to Home")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                        }
                        .padding(.vertical, 30)
                    }
                }
                .tag(1)
                .tabItem {
                    Label("Carb & Meal", systemImage: "fork.knife")
                }

                ScrollView {
                    VStack(spacing: 24) {
                        MyFoodTrackerSection(
                            selectedFoods: mySelectedFoods,
                            onAddFoods: { showFoodSelection = true },
                            onFoodTap: { food in
                                withAnimation {
                                    router.navigateToSpikeChart(food: food)
                                }
                            }
                        )
                        .padding(.horizontal, 30)
                        .padding(.top, 20)

                        Button(action: {
                            withAnimation {
                                router.backToIntro()
                            }
                        }) {
                            Text("← Back to Home")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                        }
                        .padding(.vertical, 30)
                    }
                }
                .tag(2)
                .tabItem {
                    Label("Food Tracker", systemImage: "list.bullet.rectangle")
                }
            }
        }
    }
    .sheet(isPresented: $showGlucoseInput) {
        GlucoseStorySheet(
            glucoseValue: $currentGlucose,
            previousGlucose: $previousGlucose,
            isPresented: $showGlucoseInput,
            streak: $streak,
            userName: userName
        )
    }
    .sheet(isPresented: $showFoodDatabase) {
        FoodDatabaseSheet(
            carbsConsumed: $carbsConsumed,
            carbGoal: carbGoal,
            isPresented: $showFoodDatabase
        )
    }
    .sheet(isPresented: $showCarbGoalEditor) {
        CarbGoalEditorSheet(
            carbGoal: $carbGoal,
            isPresented: $showCarbGoalEditor,
            userName: userName
        )
    }
    .sheet(isPresented: $showFoodSelection) {
        FoodSelectionModalView(
            userName: userName,
            selectedFoods: $mySelectedFoods,
            isPresented: $showFoodSelection
        )
    }
    .sheet(isPresented: $showPulseDetail) {
        PulseDetailView(
            userName: userName,
            glucoseLevel: currentGlucose,
            glucoseStatus: glucoseStatus,
            isPresented: $showPulseDetail
        )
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
        if mySelectedFoods.isEmpty && !selectedFoods.isEmpty {
            mySelectedFoods = selectedFoods
        }
    }
}
}

// MARK: - Glucose Status
enum GlucoseStatus {
    case none, safe, caution, alert
    
    var color: Color {
        switch self {
        case .none: return Color.gray.opacity(0.5)
        case .safe: return Color.green
        case .caution: return Color.orange
        case .alert: return Color.red
        }
    }
    
    var story: String {
        switch self {
        case .none: return "Today's glucose reading"
        case .safe: return "You're in control - this is your zone"
        case .caution: return "Small steps make big changes"
        case .alert: return "You've got this - take action now"
        }
    }
}

// MARK: - Choice Option Model
struct ChoiceOption: Identifiable {
    let id = UUID()
    let label: String
    let emoji: String
}

// MARK: - Helpful Factor Model
struct HelpfulFactor: Identifiable {
    let id = UUID()
    let label: String
    let emoji: String
}

// MARK: - ✨ PULSE OF THE DAY CARD
struct PulseOfTheDayCard: View {
    let glucoseLevel: Int
    let glucoseStatus: GlucoseStatus
    @Binding var userMood: Double
    let userName: String
    let onTap: () -> Void
    let onGlucoseEntry: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var dayPhaseTransition

    @State private var selectedChoiceType: String? = nil
    @State private var activityMinutes: Double = 0
    @State private var selectedHelpfulFactor: String? = nil
    @State private var now: Date = Date()
    @State private var animateBackground: Bool = false
    @State private var animateOrb: Bool = false

    @AppStorage("userActivityMinutes") private var savedActivityMinutes: Int = 0
    @AppStorage("userChoiceType") private var savedChoiceType: String = ""
    @AppStorage("userHelpfulFactor") private var savedHelpfulFactor: String = ""
    @AppStorage("lastCheckInDate") private var lastCheckInDate: String = ""

    private let clock = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private let choiceOptions: [ChoiceOption] = [
        ChoiceOption(label: "Steady & Light", emoji: "🌿"),
        ChoiceOption(label: "Comfort & Heavy", emoji: "🍞"),
        ChoiceOption(label: "Skipped medication", emoji: "💊")
    ]

    private let helpfulFactors: [HelpfulFactor] = [
        HelpfulFactor(label: "Food", emoji: "🍎"),
        HelpfulFactor(label: "Movement", emoji: "🚶"),
        HelpfulFactor(label: "Medication", emoji: "💊"),
        HelpfulFactor(label: "Mindset", emoji: "🧠")
    ]

    private var greetingPrefix: String {
        let hour = Calendar.current.component(.hour, from: now)
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default: return "Good night"
        }
    }

    private var emotionalState: PulseEmotionState {
        PulseEmotionState.fromMood(userMood)
    }

    private var guidanceMessage: String {
        guard glucoseLevel > 0 else { return "Let's listen to your body." }
        switch glucoseLevel {
        case 70...140: return "Your body is in a steadier rhythm right now."
        case 141...180: return "Your body is working a little harder this morning."
        case 181...: return "Your body needs gentle support right now."
        default: return "Your body needs fuel and calm support right now."
        }
    }

    private var orbColor: Color {
        if glucoseLevel > 180 { return Color(red: 0.92, green: 0.52, blue: 0.35) }
        if glucoseLevel > 140 { return Color(red: 0.9, green: 0.64, blue: 0.38) }
        if selectedChoiceType == "Steady & Light" || activityMinutes >= 20 { return Color(red: 0.3, green: 0.7, blue: 0.58) }
        return Color(red: 0.35, green: 0.58, blue: 0.88)
    }

    private var backgroundColors: [Color] {
        if glucoseLevel > 180 {
            return [Color(red: 0.98, green: 0.92, blue: 0.88), Color(red: 0.97, green: 0.86, blue: 0.78)]
        }
        if glucoseLevel > 140 {
            return [Color(red: 0.97, green: 0.94, blue: 0.88), Color(red: 0.97, green: 0.9, blue: 0.84)]
        }
        return [Color(red: 0.9, green: 0.96, blue: 1.0), Color(red: 0.9, green: 0.98, blue: 0.94)]
    }

    private var shouldShowEveningReflection: Bool {
        let hour = Calendar.current.component(.hour, from: now)
        return (hour >= 18 || hour < 5) || (selectedChoiceType == "Steady & Light" && activityMinutes >= 20)
    }

    private var estimatedEveningLevel: Int {
        guard glucoseLevel > 0 else { return 0 }
        let choiceDrop = selectedChoiceType == "Steady & Light" ? 20 : 8
        let movementDrop = Int(activityMinutes * 1.1)
        return max(85, glucoseLevel - choiceDrop - movementDrop)
    }

    private var finalStateReady: Bool {
        shouldShowEveningReflection && selectedHelpfulFactor != nil
    }
    
    private var isCheckInFromToday: Bool {
        guard let savedDate = ISO8601DateFormatter().date(from: lastCheckInDate) else { return false }
        return Calendar.current.isDate(savedDate, inSameDayAs: Date())
    }

    private var choiceMessage: String {
        guard let choice = selectedChoiceType else { return "" }
        switch choice {
        case "Steady & Light": return "That choice helps your body regain balance."
        case "Comfort & Heavy": return "Comfort matters. Your next choice can still steady the day."
        case "Skipped medication": return "Thank you for your honesty. Let's protect the next few hours."
        default: return ""
        }
    }

    var body: some View {
        ZStack {
            RadialGradient(
                colors: backgroundColors,
                center: animateBackground ? .topTrailing : .bottomLeading,
                startRadius: 80,
                endRadius: 640
            )
            .animation(reduceMotion ? .none : .easeInOut(duration: 7).repeatForever(autoreverses: true), value: animateBackground)

            Circle()
                .fill(orbColor.opacity(0.14))
                .frame(width: 360, height: 360)
                .blur(radius: 52)
                .opacity(0.7)

            VStack(spacing: 14) {
                headerBlock
                orbBlock

                // Keep the full pulse experience visible after selections.
                // This prevents the view from collapsing into a minimal state.
                emotionBlock
                choiceBlock
                activityBlock
                eveningBlock
                reflectionBlock

                if finalStateReady {
                    finalStateBlock
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                actionButtons
            }
            .padding(22)
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.32))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.65), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
        .onAppear {
            selectedChoiceType = savedChoiceType.isEmpty ? nil : savedChoiceType
            selectedHelpfulFactor = isCheckInFromToday && !savedHelpfulFactor.isEmpty ? savedHelpfulFactor : nil
            if !isCheckInFromToday {
                savedHelpfulFactor = ""
            }
            activityMinutes = Double(savedActivityMinutes)
            animateBackground = true
            animateOrb = true
        }
        .onReceive(clock) { date in
            now = date
        }
        .onChange(of: activityMinutes) { _ in
            savedActivityMinutes = Int(activityMinutes)
        }
        .onChange(of: selectedChoiceType) { _ in
            if let selectedChoiceType {
                savedChoiceType = selectedChoiceType
            }
        }
    }

    private var headerBlock: some View {
        VStack(spacing: 4) {
            Text("\(greetingPrefix), \(userName).")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.15, green: 0.24, blue: 0.39))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)

            Text(guidanceMessage)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(Color(red: 0.28, green: 0.36, blue: 0.48))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 10)
        }
    }

    private var orbBlock: some View {
        ZStack {
            Circle()
                .fill(orbColor.opacity(0.18))
                .frame(width: 210, height: 210)
                .scaleEffect(animateOrb ? 1.03 : 0.97)
                .animation(reduceMotion ? .none : .easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: animateOrb)

            Circle()
                .stroke(orbColor.opacity(0.35), lineWidth: 10)
                .frame(width: 184, height: 184)

            Circle()
                .trim(from: 0, to: max(0.02, min(activityMinutes / 60, 1)))
                .stroke(orbColor, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 184, height: 184)
                .animation(.spring(response: 0.9, dampingFraction: 0.82), value: activityMinutes)

            Button(action: onTap) {
                VStack(spacing: 2) {
                    if glucoseLevel > 0 {
                        Text("\(glucoseLevel)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("mg/dL")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.88))
                    } else {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                        Text("Enter")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                .frame(width: 138, height: 138)
                .background(
                    Circle()
                        .fill(LinearGradient(colors: [orbColor, orbColor.opacity(0.78)], startPoint: .topLeading, endPoint: .bottomTrailing))
                )
                .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 1))
                .shadow(color: orbColor.opacity(0.4), radius: 14, x: 0, y: 6)
            }
            .buttonStyle(PlainButtonStyle())
            .accessibilityLabel("Pulse detail")
        }
        .frame(height: 220)
    }

    private var emotionBlock: some View {
        PulseSectionCard(title: "How are you feeling right now?") {
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(PulseEmotionState.allCases) { state in
                        let selected = emotionalState == state
                        Button(action: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                userMood = state.moodValue
                            }
                            softHaptic()
                        }) {
                            Text(state.rawValue)
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundColor(selected ? .white : Color(red: 0.34, green: 0.44, blue: 0.56))
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(selected ? AnyShapeStyle(LinearGradient(colors: [orbColor, orbColor.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(Color.white.opacity(0.5)))
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }

                if emotionalState == .overwhelmed {
                    Text("It's okay to feel overwhelmed. Let's take this step by step.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.34, blue: 0.42))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var choiceBlock: some View {
        PulseSectionCard(title: "What kind of morning do you want?") {
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(choiceOptions) { option in
                        let selected = selectedChoiceType == option.label
                        Button(action: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                selectedChoiceType = option.label
                            }
                            softHaptic()
                        }) {
                            VStack(spacing: 4) {
                                Text(option.emoji)
                                    .font(.system(size: 17))
                                Text(option.label)
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundColor(selected ? .white : Color(red: 0.34, green: 0.44, blue: 0.56))
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 66)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selected ? AnyShapeStyle(LinearGradient(colors: [orbColor, orbColor.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(Color.white.opacity(0.45)))
                            )
                            .scaleEffect(selected ? 1.02 : 1)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }

                if !choiceMessage.isEmpty {
                    Text(choiceMessage)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(orbColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var activityBlock: some View {
        PulseSectionCard(title: "Move your body today?") {
            VStack(spacing: 10) {
                HStack {
                    Text("Activity")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.4, blue: 0.52))
                    Spacer()
                    Text("\(Int(activityMinutes)) min")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(orbColor)
                }

                Slider(value: $activityMinutes, in: 0...60, step: 5)
                    .tint(orbColor)

                SimplePulseGraph(color: orbColor, progress: min(activityMinutes / 60, 1))
                    .frame(height: 52)

                if activityMinutes > 0 {
                    Text("Movement is powerful medicine.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.24, green: 0.55, blue: 0.39))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var eveningBlock: some View {
        PulseSectionCard(title: shouldShowEveningReflection ? "Evening reflection" : "Day progress") {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    if shouldShowEveningReflection {
                        Image(systemName: "moon.stars.fill")
                            .foregroundColor(Color(red: 0.34, green: 0.45, blue: 0.7))
                            .matchedGeometryEffect(id: "phase", in: dayPhaseTransition)
                    } else {
                        Image(systemName: "sun.max.fill")
                            .foregroundColor(Color(red: 0.95, green: 0.69, blue: 0.24))
                            .matchedGeometryEffect(id: "phase", in: dayPhaseTransition)
                    }

                    Text(shouldShowEveningReflection ? "You gave your body stability today." : "Keep building a steady rhythm.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.42))
                }

                if shouldShowEveningReflection {
                    Text("Small decisions created big protection.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.18, green: 0.28, blue: 0.42))
                    Text("Estimated evening level: \(estimatedEveningLevel) mg/dL")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.37, green: 0.46, blue: 0.6))
                }
            }
        }
    }

    private var reflectionBlock: some View {
        PulseSectionCard(title: "What helped most today?") {
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(helpfulFactors) { factor in
                        let selected = selectedHelpfulFactor == factor.label
                        Button(action: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                selectedHelpfulFactor = factor.label
                                savedHelpfulFactor = factor.label
                                lastCheckInDate = ISO8601DateFormatter().string(from: Date())
                            }
                            softHaptic()
                        }) {
                            VStack(spacing: 4) {
                                Text(factor.emoji)
                                    .font(.system(size: 14))
                                Text(factor.label)
                                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                                    .foregroundColor(selected ? .white : Color(red: 0.35, green: 0.45, blue: 0.56))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(selected ? AnyShapeStyle(LinearGradient(colors: [orbColor, orbColor.opacity(0.74)], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(Color.white.opacity(0.45)))
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }

                if let selectedHelpfulFactor {
                    Text("\(selectedHelpfulFactor) helps you most.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(orbColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var finalStateBlock: some View {
        VStack(spacing: 8) {
            Circle()
                .fill(orbColor.opacity(0.3))
                .frame(width: 78, height: 78)
                .overlay(Circle().fill(orbColor).frame(width: 46, height: 46))
                .shadow(color: orbColor.opacity(0.3), radius: 10, x: 0, y: 4)

            Text("You're not managing diabetes.")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.14, green: 0.24, blue: 0.4))
                .multilineTextAlignment(.center)

            Text("You're building balance.")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.14, green: 0.24, blue: 0.4))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            if glucoseLevel == 0 {
                Text("Enter today's glucose")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.31, blue: 0.47))

                Button(action: onGlucoseEntry) {
                    Text("Start Daily Pulse")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(LinearGradient(colors: [orbColor, orbColor.opacity(0.76)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                Button(action: onGlucoseEntry) {
                    Label("Update Reading", systemImage: "arrow.clockwise.circle.fill")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(LinearGradient(colors: [orbColor, orbColor.opacity(0.76)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }

            Button(action: onTap) {
                Text("View Pulse Details")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.35, green: 0.45, blue: 0.56))
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    private func softHaptic() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred()
        #endif
    }
}

private enum PulseEmotionState: String, CaseIterable, Identifiable {
    case overwhelmed = "Overwhelmed"
    case neutral = "Neutral"
    case calm = "Calm"
    case empowered = "Empowered"

    var id: String { rawValue }

    var moodValue: Double {
        switch self {
        case .overwhelmed: return 0.15
        case .neutral: return 0.42
        case .calm: return 0.68
        case .empowered: return 0.9
        }
    }

    static func fromMood(_ mood: Double) -> PulseEmotionState {
        switch mood {
        case 0..<0.27: return .overwhelmed
        case 0.27..<0.55: return .neutral
        case 0.55..<0.8: return .calm
        default: return .empowered
        }
    }
}

private struct PulseSectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.15, green: 0.25, blue: 0.4))
            content
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.55), lineWidth: 1)
        )
        .cornerRadius(14)
    }
}

private struct SimplePulseGraph: View {
    let color: Color
    let progress: Double

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let p = min(max(progress, 0.05), 1)
            let dotX = width * p
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.38))

                Path { path in
                    path.move(to: CGPoint(x: 6, y: proxy.size.height * 0.72))
                    path.addCurve(
                        to: CGPoint(x: width - 6, y: proxy.size.height * (0.72 - (0.36 * p))),
                        control1: CGPoint(x: width * 0.32, y: proxy.size.height * 0.78),
                        control2: CGPoint(x: width * 0.68, y: proxy.size.height * 0.35)
                    )
                }
                .trim(from: 0, to: p)
                .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .animation(.easeInOut(duration: 0.7), value: p)

                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                    .shadow(color: color.opacity(0.5), radius: 3, x: 0, y: 0)
                    .position(x: max(8, dotX), y: proxy.size.height * (0.72 - (0.36 * p)))
            }
        }
    }
}


// MARK: - PULSE DETAIL VIEW
struct PulseDetailView: View {
    let userName: String
    let glucoseLevel: Int
    let glucoseStatus: GlucoseStatus
    @Binding var isPresented: Bool
    
    @State private var selectedTab: Int = 0
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color(red: 0.98, green: 0.97, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Text("Pulse of Your Day")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Spacer()
                    
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(Color.gray.opacity(0.5))
                    }
                }
                .padding(24)
                
                HStack(spacing: 16) {
                    TabButton(title: "Today", isSelected: selectedTab == 0, color: glucoseStatus.color) {
                        withAnimation { selectedTab = 0 }
                    }
                    TabButton(title: "Pulse Log History", isSelected: selectedTab == 1, color: glucoseStatus.color) {
                        withAnimation { selectedTab = 1 }
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
                
                ScrollView {
                    if selectedTab == 0 {
                        TodayTabContent(glucoseLevel: glucoseLevel, userName: userName)
                            .padding(24)
                    } else {
                        PulseLogHistoryTabContent()
                            .padding(24)
                    }
                }
                
                Spacer()
                
                Button(action: { isPresented = false }) {
                    Text("Back to Dashboard")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(glucoseStatus.color)
                        .cornerRadius(14)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(24)
            }
        }
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? color : Color(red: 0.5, green: 0.55, blue: 0.65))
                
                if isSelected {
                    Capsule()
                        .fill(color)
                        .frame(height: 3)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TodayTabContent: View {
    let glucoseLevel: Int
    let userName: String
    @State private var selectedTipID: String? = nil
    
    private struct MeaningTip: Identifiable {
        let id: String
        let emoji: String
        let title: String
        let description: String
        let howTo: String
    }
    
    private var zoneColor: Color {
        if glucoseLevel < 70 { return Color(red: 0.95, green: 0.45, blue: 0.45) }
        if glucoseLevel <= 140 { return Color(red: 0.25, green: 0.72, blue: 0.42) }
        return Color(red: 0.96, green: 0.58, blue: 0.22)
    }
    
    private var zoneTitle: String {
        if glucoseLevel < 70 { return "Below Safe Zone" }
        if glucoseLevel <= 140 { return "In Safe Zone" }
        return "Above Safe Zone"
    }
    
    private var tips: [MeaningTip] {
        if glucoseLevel < 70 {
            return [
                MeaningTip(
                    id: "energy",
                    emoji: "🔋",
                    title: "Energy Is Low",
                    description: "Your body needs quick fuel now.",
                    howTo: "Take 15g fast carbs now (juice or glucose tabs), recheck in 15 minutes, and keep emergency carbs nearby. You are taking control with every step."
                ),
                MeaningTip(
                    id: "focus",
                    emoji: "🧠",
                    title: "Mind Needs Support",
                    description: "Low glucose can affect focus and clarity.",
                    howTo: "Pause for 2 minutes, sit safely, and follow your low-sugar plan first. Once better, eat a balanced snack with protein to stay steady."
                ),
                MeaningTip(
                    id: "safety",
                    emoji: "🛡️",
                    title: "Safety First",
                    description: "Treating early prevents a harder crash.",
                    howTo: "Tell someone nearby if needed, avoid driving/exercise right now, and track what caused this so tomorrow gets easier."
                )
            ]
        } else if glucoseLevel <= 140 {
            return [
                MeaningTip(
                    id: "energy",
                    emoji: "⚡",
                    title: "Energy Stable",
                    description: "Your body has steady fuel right now.",
                    howTo: "Keep this win going: regular meals, hydration, and small movement after meals. Your consistency is already working."
                ),
                MeaningTip(
                    id: "focus",
                    emoji: "🧠",
                    title: "Focus Strong",
                    description: "Balanced glucose supports clear thinking.",
                    howTo: "Protect this clarity with a simple plan: balanced plate, mindful portions, and medication timing. You are building long-term strength."
                ),
                MeaningTip(
                    id: "control",
                    emoji: "💪",
                    title: "Control Mode",
                    description: "You are in your target zone.",
                    howTo: "Celebrate this moment and repeat what worked today. One good routine, repeated daily, creates real freedom."
                )
            ]
        } else {
            return [
                MeaningTip(
                    id: "trend",
                    emoji: "📈",
                    title: "Glucose Is Elevated",
                    description: "Your body is asking for support now.",
                    howTo: "Start with a 10-15 minute walk if safe, drink water, and avoid extra sugary carbs this hour. A small reset now makes a big difference."
                ),
                MeaningTip(
                    id: "recovery",
                    emoji: "🌿",
                    title: "Recovery Opportunity",
                    description: "This is a correction moment, not failure.",
                    howTo: "Choose your next meal with fiber + protein first. Keep carbs measured and steady. You are learning your pattern and getting better daily."
                ),
                MeaningTip(
                    id: "plan",
                    emoji: "🎯",
                    title: "Action Plan",
                    description: "A calm plan brings numbers down safely.",
                    howTo: "Recheck soon as advised by your care plan, take medication as prescribed, and note the trigger. You are leading your health, one decision at a time."
                )
            ]
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Your Number")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                HStack(spacing: 16) {
                    VStack(spacing: 4) {
                        Text("\(glucoseLevel)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                        Text("mg/dL")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 4) {
                            Circle().fill(zoneColor).frame(width: 8, height: 8)
                            Text(zoneTitle).font(.system(size: 14, weight: .semibold, design: .rounded))
                        }
                        Text("70 — 140 mg/dL").font(.system(size: 12, weight: .regular, design: .rounded)).foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    }
                }
                .padding(16)
                .background(zoneColor.opacity(0.12))
                .cornerRadius(12)
            }
            .padding(24)
            .background(Color.white)
            .cornerRadius(16)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("What This Means")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text("Tap a point for a quick plan")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.45, green: 0.5, blue: 0.6))
                
                VStack(spacing: 16) {
                    ForEach(tips) { tip in
                        VStack(spacing: 8) {
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    selectedTipID = (selectedTipID == tip.id) ? nil : tip.id
                                }
                            }) {
                                HStack(alignment: .top, spacing: 12) {
                                    Text(tip.emoji)
                                        .font(.system(size: 24))
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(tip.title)
                                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                                            .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                                        
                                        Text(tip.description)
                                            .font(.system(size: 13, weight: .regular, design: .rounded))
                                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: selectedTipID == tip.id ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(zoneColor.opacity(0.85))
                                }
                                .padding(12)
                                .background(Color.white.opacity(0.5))
                                .cornerRadius(10)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            if selectedTipID == tip.id {
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "sparkles")
                                        .foregroundColor(zoneColor)
                                    Text(tip.howTo)
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                        .foregroundColor(Color(red: 0.27, green: 0.36, blue: 0.5))
                                    Spacer(minLength: 0)
                                }
                                .padding(12)
                                .background(zoneColor.opacity(0.12))
                                .cornerRadius(10)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                        }
                    }
                }
            }
            .padding(24)
            .background(Color.white)
            .cornerRadius(16)
        }
    }
}

private struct PulseLogEntry: Identifiable, Codable {
    let id: String
    let value: Int
    let timestamp: TimeInterval
    
    var date: Date { Date(timeIntervalSince1970: timestamp) }
}

private enum PulseLogStore {
    static let key = "pulseLogHistoryV1"
    static let maxEntries = 45
    
    static func load() -> [PulseLogEntry] {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let logs = try? JSONDecoder().decode([PulseLogEntry].self, from: data)
        else {
            return []
        }
        return logs.sorted { $0.timestamp > $1.timestamp }
    }
    
    static func append(value: Int, date: Date = Date()) {
        var logs = load()
        let dayID = dateIdentifier(for: date)
        let entry = PulseLogEntry(id: dayID, value: value, timestamp: date.timeIntervalSince1970)
        
        if let index = logs.firstIndex(where: { $0.id == dayID }) {
            logs[index] = entry
        } else {
            logs.append(entry)
        }
        
        logs.sort { $0.timestamp > $1.timestamp }
        logs = Array(logs.prefix(maxEntries))
        
        if let encoded = try? JSONEncoder().encode(logs) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    private static func dateIdentifier(for date: Date) -> String {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        return String(format: "%04d-%02d-%02d", year, month, day)
    }
}

struct PulseLogHistoryTabContent: View {
    @State private var logs: [PulseLogEntry] = []
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pulse Log History")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            
            Text("Last 45 days")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            
            if logs.isEmpty {
                Text("No pulse logs yet. Add today's reading to start your history.")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.45, green: 0.5, blue: 0.6))
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .cornerRadius(12)
            } else {
                VStack(spacing: 10) {
                    ForEach(logs) { log in
                        HStack {
                            Text(dateFormatter.string(from: log.date))
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(Color(red: 0.32, green: 0.4, blue: 0.5))
                            
                            Spacer()
                            
                            Text("\(log.value) mg/dL")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        }
                        .padding(12)
                        .background(Color.white)
                        .cornerRadius(10)
                    }
                }
            }
        }
        .onAppear {
            logs = PulseLogStore.load()
        }
    }
}

// MARK: - Next Step Model
struct NextStep: Identifiable {
    let id: String
    let emoji: String
    let title: String
    let description: String
    let story: String
}

// MARK: - Food Database Model
struct FoodDatabaseItem: Identifiable {
    let id = UUID()
    let emoji: String
    let name: String
    let carbs: Int
    let serving: String
    let category: String
}

// MARK: - MY FOOD TRACKER SECTION
struct MyFoodTrackerSection: View {
    let selectedFoods: [FoodItem]
    let onAddFoods: () -> Void
    let onFoodTap: (FoodItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("🍽️ My Food Tracker")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text(selectedFoods.isEmpty ? "Track foods to understand glucose impact" : "Tap any food to see glucose impact")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                }
                
                Spacer()
            }
            
            if selectedFoods.isEmpty {
                Button(action: onAddFoods) {
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.blue)
                        }
                        
                        VStack(spacing: 8) {
                            Text("Add Your Foods")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                            
                            Text("Select 3+ foods you eat regularly to track their glucose impact")
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                                .multilineTextAlignment(.center)
                        }
                        
                        Text("Tap to Get Started →")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(Color.blue)
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.blue.opacity(0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.blue.opacity(0.2), style: StrokeStyle(lineWidth: 2, dash: [10, 5]))
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 16) {
                    ForEach(selectedFoods) { food in
                        FoodStoryCard(food: food) {
                            onFoodTap(food)
                        }
                    }
                }
                
                Button(action: onAddFoods) {
                    HStack {
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 20))
                        Text("Manage Foods")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.blue.opacity(0.08))
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
    }
}

// MARK: - FOOD SELECTION MODAL VIEW
struct FoodSelectionModalView: View {
    let userName: String
    @Binding var selectedFoods: [FoodItem]
    @Binding var isPresented: Bool
    
    @State private var tempSelectedFoods: [FoodItem] = []
    
    let allFoods: [FoodItem] = [
        FoodItem(name: "Rice", emoji: "🍚", carbs: 45, category: .indian),
        FoodItem(name: "Roti", emoji: "🫓", carbs: 15, category: .indian),
        FoodItem(name: "Dal", emoji: "🥘", carbs: 20, category: .indian),
        FoodItem(name: "Paratha", emoji: "🥙", carbs: 35, category: .indian),
        FoodItem(name: "Idli", emoji: "🍘", carbs: 12, category: .indian),
        FoodItem(name: "Dosa", emoji: "🌮", carbs: 28, category: .indian),
        FoodItem(name: "Pizza", emoji: "🍕", carbs: 40, category: .international),
        FoodItem(name: "Pasta", emoji: "🍝", carbs: 43, category: .international),
        FoodItem(name: "Burger", emoji: "🍔", carbs: 35, category: .international),
        FoodItem(name: "Samosa", emoji: "🥟", carbs: 30, category: .snacks),
        FoodItem(name: "Pakora", emoji: "🍤", carbs: 25, category: .snacks),
        FoodItem(name: "Biscuit", emoji: "🍪", carbs: 20, category: .snacks),
        FoodItem(name: "Lassi", emoji: "🥛", carbs: 28, category: .drinks),
        FoodItem(name: "Chai", emoji: "☕", carbs: 15, category: .drinks),
        FoodItem(name: "Juice", emoji: "🧃", carbs: 25, category: .drinks)
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.95, blue: 0.90),
                    Color(red: 1.0, green: 0.98, blue: 0.95),
                    Color(red: 0.98, green: 0.96, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Select Your Foods")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                        
                        Text("Choose 3+ foods you eat regularly")
                            .font(.system(size: 18, weight: .regular, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                    }
                    
                    Spacer()
                    
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color.gray.opacity(0.5))
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 30)
                .padding(.bottom, 20)
                
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ForEach(allFoods) { food in
                            SelectableFoodCard(
                                food: food,
                                isSelected: tempSelectedFoods.contains(food)
                            ) {
                                toggleFood(food)
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 200)
                }
                
                VStack(spacing: 16) {
                    HStack {
                        Text("\(tempSelectedFoods.count) FOODS SELECTED")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.5))
                        
                        Spacer()
                        
                        if !tempSelectedFoods.isEmpty {
                            Button(action: {
                                tempSelectedFoods.removeAll()
                            }) {
                                Text("Clear All")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    Button(action: {
                        selectedFoods = tempSelectedFoods
                        isPresented = false
                    }) {
                        HStack(spacing: 12) {
                            Text("SAVE SELECTION")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            LinearGradient(
                                colors: tempSelectedFoods.count >= 3 ? [Color.green, Color.blue] : [Color.gray, Color.gray.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: tempSelectedFoods.count >= 3 ? Color.green.opacity(0.4) : Color.clear, radius: 15, x: 0, y: 8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(tempSelectedFoods.count < 3)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                }
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: -5)
                )
            }
        }
        .onAppear {
            tempSelectedFoods = selectedFoods
        }
    }
    
    private func toggleFood(_ food: FoodItem) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if let index = tempSelectedFoods.firstIndex(of: food) {
                tempSelectedFoods.remove(at: index)
            } else {
                tempSelectedFoods.append(food)
            }
        }
    }
}

// MARK: - Selectable Food Card
struct SelectableFoodCard: View {
    let food: FoodItem
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Text(food.emoji)
                    .font(.system(size: 50))
                
                Text(food.name)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    Text("\(food.carbs)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                    Text("g")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(carbColor(for: food.carbs))
                )
            }
            .frame(maxWidth: .infinity)
            .frame(height: 160)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isSelected ? Color.green : Color.white.opacity(0.5),
                                lineWidth: isSelected ? 3 : 1.5
                            )
                    )
                    .shadow(color: .black.opacity(isSelected ? 0.15 : 0.06), radius: isSelected ? 12 : 8, x: 0, y: 4)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func carbColor(for carbs: Int) -> Color {
        switch carbs {
        case 0..<20:
            return Color.green
        case 20..<35:
            return Color.orange
        default:
            return Color.red.opacity(0.8)
        }
    }
}

// MARK: - Carb Goal Editor Sheet
struct CarbGoalEditorSheet: View {
    @Binding var carbGoal: Int
    @Binding var isPresented: Bool
    let userName: String
    
    @State private var newGoal: String = ""
    @FocusState private var isGoalFocused: Bool
    
    private let commonGoals = [100, 125, 150, 175, 200, 225, 250, 275, 300]
    
    init(carbGoal: Binding<Int>, isPresented: Binding<Bool>, userName: String) {
        self._carbGoal = carbGoal
        self._isPresented = isPresented
        self.userName = userName
        self._newGoal = State(initialValue: "\(carbGoal.wrappedValue)")
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color(red: 0.98, green: 0.97, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                HStack {
                    Text("🎯 Set Daily Carb Goal")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Spacer()
                    
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(Color.gray.opacity(0.5))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                
                VStack(spacing: 16) {
                    Text("Set your daily carbohydrate goal")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                        .multilineTextAlignment(.center)
                    
                    Text("This helps you track your daily carbohydrate intake")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                
                VStack(spacing: 12) {
                    Text("Enter Custom Goal")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    HStack {
                        Image(systemName: "target")
                            .font(.system(size: 20))
                            .foregroundColor(.blue)
                        
                        TextField("Enter grams", text: $newGoal)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .keyboardType(.numberPad)
                            .focused($isGoalFocused)
                            .multilineTextAlignment(.center)
                        
                        Text("g")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(isGoalFocused ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
                            )
                    )
                }
                .padding(.horizontal, 24)
                
                VStack(spacing: 12) {
                    Text("Quick Suggestions")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(commonGoals, id: \.self) { goal in
                            Button(action: {
                                newGoal = "\(goal)"
                            }) {
                                Text("\(goal)g")
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundColor(goal == carbGoal ? .white : .blue)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(goal == carbGoal ? Color.blue : Color.blue.opacity(0.1))
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                
                VStack(spacing: 12) {
                    if let goalValue = Int(newGoal), goalValue > 0 {
                        let description = getGoalDescription(goalValue)
                        
                        VStack(spacing: 8) {
                            Text(description.title)
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                            
                            Text(description.message)
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                                .multilineTextAlignment(.center)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.blue.opacity(0.08))
                        )
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                VStack(spacing: 12) {
                    Button(action: {
                        if let goal = Int(newGoal), goal > 0 {
                            carbGoal = goal
                            isPresented = false
                        }
                    }) {
                        Text("Save Goal")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(newGoal.isEmpty || Int(newGoal) == nil || Int(newGoal)! <= 0)
                    .opacity((newGoal.isEmpty || Int(newGoal) == nil || Int(newGoal)! <= 0) ? 0.5 : 1)
                    
                    Button(action: { isPresented = false }) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
        }
    }
    
    private func getGoalDescription(_ goal: Int) -> (title: String, message: String) {
        switch goal {
        case ..<100:
            return ("Very Low Carb", "This is a strict low-carb approach, typically for advanced users or specific dietary plans.")
        case 100..<150:
            return ("Moderate Low Carb", "A balanced approach for steady glucose control. Good for beginners.")
        case 150..<200:
            return ("Standard Goal", "Common recommendation for balanced nutrition and glucose management.")
        case 200..<250:
            return ("Flexible Goal", "Allows more variety in food choices while maintaining control.")
        case 250...:
            return ("Higher Carb Goal", "Suitable for active individuals or those with higher energy needs.")
        default:
            return ("Custom Goal", "Your personalized daily carbohydrate target.")
        }
    }
}

// Continuing in next file due to length...
// MARK: - CARB & MEAL HELPER SECTION
struct CarbAndMealHelpersSection: View {
    @Binding var carbsConsumed: Int
    @Binding var carbGoal: Int
    let carbsRemaining: Int
    let onShowDatabase: () -> Void
    let onEditGoal: () -> Void
    
    @State private var tempCarbInput: String = ""
    @State private var showResetAlert: Bool = false
    @State private var showSuccessAnimation: Bool = false
    @FocusState private var isInputFocused: Bool
    
    // FIXED: Explicitly typed preview options
    private struct PreviewOption {
        let label: String
        let grams: Int
    }
    
    private let previewOptions: [PreviewOption] = [
        PreviewOption(label: "Small Snack", grams: 25),
        PreviewOption(label: "Light Meal", grams: 50),
        PreviewOption(label: "Full Meal", grams: 75)
    ]

    var carbPercentage: Double {
        guard carbGoal > 0 else { return 0 }
        let pct = (Double(carbsConsumed) / Double(carbGoal)) * 100
        return min(max(pct, 0), 200)
    }
    
    var budgetStatus: String {
        if carbsRemaining < 0 {
            return "⚠️ Over Budget"
        } else if carbsRemaining < 30 {
            return "⏰ Running Low"
        } else if carbsRemaining < carbGoal * Int(0.3) {
            return "✅ On Track"
        } else {
            return "🎯 Great Shape"
        }
    }
    
    var budgetColor: Color {
        if carbsRemaining < 0 {
            return .red
        } else if carbsRemaining < 30 {
            return .orange
        } else {
            return .green
        }
    }
    
    var body: some View {
        mainContainer
    }
    
    private var mainContainer: some View {
        VStack(alignment: .leading, spacing: 24) {
            header
            budgetCard
            quickAdd
            whatIfPreview
            databaseButton
        }
        .padding(26)
        .background(backgroundCard)
        .alert("Reset Carb Tracker?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset to 0g", role: .destructive) { resetCarbs() }
        } message: {
            Text("This will reset your carb count to 0g for today. Your daily goal (\(carbGoal)g) will stay the same.")
        }
    }
    
    private var backgroundCard: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(Color.white)
            .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 10)
    }
    
    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text("🍽️ Carb & Meal Helper")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Button(action: onEditGoal) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.blue)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                Text("Track your daily carbs - Goal: \(carbGoal)g")
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
            Spacer()
            if carbsConsumed > 0 { resetButton }
        }
    }
    
    private var resetButton: some View {
        Button(action: { showResetAlert = true }) {
            VStack(spacing: 4) {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.system(size: 24))
                Text("Reset")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
            }
            .foregroundColor(.red)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var budgetCard: some View {
        VStack(spacing: 20) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    labelRow(systemName: budgetIconName(), title: "Carbs Left Today", color: budgetColor)
                    remainingRow
                    statusBadge
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 8) {
                    consumedRow
                    Button(action: onEditGoal) {
                        HStack(spacing: 4) {
                            Text("Goal: \(carbGoal)g")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                            Image(systemName: "pencil")
                                .font(.system(size: 10))
                                .foregroundColor(.blue)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    percentageBadge
                }
            }
            progressBar
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: budgetColor.opacity(0.15), radius: 12, x: 0, y: 6)
        )
    }
    
    private var quickAdd: some View {
        VStack(spacing: 16) {
            quickAddHeader
            quickAddRow
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.blue.opacity(0.04)))
    }
    
    private var whatIfPreview: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "eye.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.purple)
                Text("Quick Add Preview")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                ForEach(0..<previewOptions.count, id: \.self) { index in
                    let option = previewOptions[index]
                    Button(action: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            carbsConsumed += option.grams
                            showSuccessAnimation = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            withAnimation { showSuccessAnimation = false }
                        }
                    }) {
                        VStack(spacing: 8) {
                            Text(option.label)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                            
                            Text("+\(option.grams)g")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.blue)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.blue.opacity(0.2), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.purple.opacity(0.04)))
    }
    
    private var quickAddHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(.blue)
            Text("Quick Add Carbs")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var quickAddRow: some View {
        HStack(spacing: 12) {
            quickAddField
            addButton
        }
    }
    
    private var quickAddField: some View {
        HStack(spacing: 12) {
            Image(systemName: "fork.knife")
                .font(.system(size: 20))
                .foregroundColor(.blue.opacity(0.7))
            TextField("e.g. 45", text: $tempCarbInput)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .keyboardType(.numberPad)
                .focused($isInputFocused)
            if !tempCarbInput.isEmpty { gramsSuffix }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isInputFocused ? Color.blue.opacity(0.5) : Color.blue.opacity(0.2), lineWidth: isInputFocused ? 2 : 1.5)
                )
        )
    }
    
    private var gramsSuffix: some View {
        Text("grams")
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
    }
    
    private var addButton: some View {
        Button(action: addCarbs) {
            VStack(spacing: 4) {
                Image(systemName: showSuccessAnimation ? "checkmark.circle.fill" : "plus.circle.fill")
                    .font(.system(size: 24))
                Text("Add")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(width: 80, height: 80)
            .background(addButtonBackground)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(tempCarbInput.isEmpty)
        .opacity(tempCarbInput.isEmpty ? 0.5 : 1.0)
        .animation(.spring(response: 0.3), value: showSuccessAnimation)
    }
    
    private var addButtonBackground: some View {
        let colors: [Color] = showSuccessAnimation ? [Color.green, Color.green.opacity(0.8)] : [Color.blue, Color.cyan]
        return RoundedRectangle(cornerRadius: 16)
            .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .shadow(color: (showSuccessAnimation ? Color.green : Color.blue).opacity(0.4), radius: 12, x: 0, y: 6)
    }
    
    private var databaseButton: some View {
        Button(action: onShowDatabase) {
            HStack(spacing: 16) {
                ZStack { databaseIconCircle; databaseIcon }
                databaseTexts
                Spacer()
                databaseCTA
            }
            .padding(20)
            .background(databaseButtonBackground)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var databaseIconCircle: some View {
        Circle()
            .fill(LinearGradient(colors: [Color.green.opacity(0.2), Color.blue.opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: 56, height: 56)
    }
    
    private var databaseIcon: some View { Text("🍽️").font(.system(size: 32)) }
    
    private var databaseTexts: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Browse Food Database")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            Text("56 foods with accurate carb info")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
        }
    }
    
    private var databaseCTA: some View {
        VStack(spacing: 4) {
            Image(systemName: "arrow.right.circle.fill")
                .font(.system(size: 32))
                .foregroundColor(.blue)
            Text("Open")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(.blue)
        }
    }
    
    private var databaseButtonBackground: some View {
        RoundedRectangle(cornerRadius: 18)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 18).stroke(
                    LinearGradient(colors: [Color.blue.opacity(0.3), Color.green.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 2
                )
            )
            .shadow(color: .blue.opacity(0.12), radius: 16, x: 0, y: 8)
    }
    
    private var remainingRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text("\(carbsRemaining)")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundColor(budgetColor)
            Text("g")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
        }
    }
    
    private var consumedRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text("\(carbsConsumed)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            Text("/ \(carbGoal)g")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
        }
    }
    
    private var statusBadge: some View {
        Text(budgetStatus)
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundColor(budgetColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(budgetStatusBackground)
            .cornerRadius(8)
    }
    
    private var budgetStatusBackground: Color { budgetColor.opacity(0.12) }
    
    private var percentageBadge: some View {
        let over = carbPercentage > 100
        let iconName: String = over ? "arrow.up.circle.fill" : "chart.bar.fill"
        let fillColor: Color = over ? .red : .blue
        return HStack(spacing: 4) {
            Image(systemName: iconName).font(.system(size: 12))
            Text("\(Int(carbPercentage))% used").font(.system(size: 13, weight: .bold, design: .rounded))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Capsule().fill(fillColor))
    }
    
    private var progressBar: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .leading) {
                progressBackground
                progressFill
            }
            markersRow
        }
    }
    
    private var progressBackground: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.gray.opacity(0.08))
            .frame(height: 20)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.15), lineWidth: 1))
    }
    
    private var progressFill: some View {
        GeometryReader { geometry in
            let clamped = max(0, min(carbPercentage, 100))
            let width = geometry.size.width * CGFloat(clamped / 100)
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: getProgressGradient(), startPoint: .leading, endPoint: .trailing))
                    .frame(width: width, height: 20)
                if showSuccessAnimation { shimmerOverlay(width: width) }
            }
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: clamped)
        }
        .frame(height: 20)
    }
    
    private func shimmerOverlay(width: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(LinearGradient(colors: [.white.opacity(0), .white.opacity(0.4), .white.opacity(0)], startPoint: .leading, endPoint: .trailing))
            .frame(width: width)
    }
    
    private var markersRow: some View {
        HStack {
            Text("0%")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.6))
            Spacer()
            Text("25%")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.6))
            Spacer()
            Text("50%")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.6))
            Spacer()
            Text("75%")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.6))
            Spacer()
            Text("100%")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(carbPercentage >= 100 ? Color.red : Color.gray.opacity(0.6))
        }
    }
    
    private func budgetIconName() -> String {
        if carbsRemaining < 0 { return "exclamationmark.triangle.fill" }
        if carbsRemaining < 30 { return "clock.fill" }
        return "checkmark.circle.fill"
    }
    
    private func getProgressGradient() -> [Color] {
        if carbPercentage > 100 { return [Color.red, Color.orange, Color.red.opacity(0.8)] }
        if carbPercentage > 75 { return [Color.orange, Color.yellow, Color.orange.opacity(0.8)] }
        return [Color.green, Color.blue, Color.cyan]
    }
    
    private func addCarbs() {
        if let carbs = Int(tempCarbInput), carbs > 0 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                carbsConsumed += carbs
                showSuccessAnimation = true
            }
            tempCarbInput = ""
            isInputFocused = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation { showSuccessAnimation = false }
            }
        }
    }
    
    private func resetCarbs() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            carbsConsumed = 0
        }
    }
    
    private func labelRow(systemName: String, title: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemName)
                .font(.system(size: 16))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
        }
    }
}

// MARK: - FOOD DATABASE SHEET
struct FoodDatabaseSheet: View {
    @Binding var carbsConsumed: Int
    let carbGoal: Int
    @Binding var isPresented: Bool
    
    @State private var selectedFood: FoodDatabaseItem? = nil
    @State private var selectedPortionSize: Int = 1
    
    let foodDatabase: [FoodDatabaseItem] = [
        FoodDatabaseItem(emoji: "🫔", name: "Paratha (Stuffed)", carbs: 50, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🫔", name: "Naan", carbs: 35, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🫔", name: "Puri", carbs: 28, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🫔", name: "Bhatura", carbs: 60, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🍚", name: "White Rice", carbs: 45, serving: "1 cup cooked", category: "Indian"),
        FoodDatabaseItem(emoji: "🍚", name: "Basmati Rice", carbs: 48, serving: "1 cup cooked", category: "Indian"),
        FoodDatabaseItem(emoji: "🥘", name: "Biryani", carbs: 70, serving: "1 serving", category: "Indian"),
        FoodDatabaseItem(emoji: "🥘", name: "Pulao", carbs: 55, serving: "1 serving", category: "Indian"),
        FoodDatabaseItem(emoji: "🥘", name: "Fried Rice", carbs: 40, serving: "1 cup", category: "Indian"),
        FoodDatabaseItem(emoji: "🥟", name: "Samosa", carbs: 28, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🫔", name: "Kachori", carbs: 32, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🥞", name: "Dosa", carbs: 35, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🍢", name: "Idli", carbs: 22, serving: "2 pieces", category: "Indian"),
        FoodDatabaseItem(emoji: "🍲", name: "Upma", carbs: 28, serving: "1 cup", category: "Indian"),
        FoodDatabaseItem(emoji: "🍝", name: "Pakora", carbs: 20, serving: "4 pieces", category: "Indian"),
        FoodDatabaseItem(emoji: "🍖", name: "Gulab Jamun", carbs: 35, serving: "2 pieces", category: "Indian"),
        FoodDatabaseItem(emoji: "🟡", name: "Jalebi", carbs: 38, serving: "2 pieces", category: "Indian"),
        FoodDatabaseItem(emoji: "🧈", name: "Barfi", carbs: 32, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🍮", name: "Kheer", carbs: 40, serving: "1 bowl", category: "Indian"),
        FoodDatabaseItem(emoji: "🧁", name: "Laddu", carbs: 28, serving: "1 piece", category: "Indian"),
        FoodDatabaseItem(emoji: "🍶", name: "Lassi (Sweet)", carbs: 22, serving: "1 cup", category: "Indian"),
        FoodDatabaseItem(emoji: "☕", name: "Sweet Coffee", carbs: 18, serving: "1 cup", category: "Indian"),
        FoodDatabaseItem(emoji: "🧃", name: "Fruit Juice", carbs: 24, serving: "1 cup", category: "Indian"),
        FoodDatabaseItem(emoji: "🫘", name: "Dal (Lentils)", carbs: 20, serving: "1 cup", category: "Indian"),
        FoodDatabaseItem(emoji: "🍞", name: "White Bread", carbs: 14, serving: "1 slice", category: "Western"),
        FoodDatabaseItem(emoji: "🥐", name: "Croissant", carbs: 25, serving: "1 piece", category: "Western"),
        FoodDatabaseItem(emoji: "🍞", name: "Bagel", carbs: 53, serving: "1 bagel", category: "Western"),
        FoodDatabaseItem(emoji: "🧈", name: "Muffin", carbs: 42, serving: "1 muffin", category: "Western"),
        FoodDatabaseItem(emoji: "🍝", name: "Pasta", carbs: 40, serving: "1 cup cooked", category: "Western"),
        FoodDatabaseItem(emoji: "🍝", name: "Spaghetti", carbs: 38, serving: "1 cup cooked", category: "Western"),
        FoodDatabaseItem(emoji: "🍝", name: "Mac & Cheese", carbs: 45, serving: "1 cup", category: "Western"),
        FoodDatabaseItem(emoji: "🍔", name: "Burger", carbs: 38, serving: "1 burger", category: "Western"),
        FoodDatabaseItem(emoji: "🍕", name: "Pizza Slice", carbs: 25, serving: "1 slice", category: "Western"),
        FoodDatabaseItem(emoji: "🌭", name: "Hot Dog", carbs: 28, serving: "1 piece", category: "Western"),
        FoodDatabaseItem(emoji: "🌯", name: "Burrito", carbs: 55, serving: "1 piece", category: "Western"),
        FoodDatabaseItem(emoji: "🌮", name: "Taco", carbs: 18, serving: "1 piece", category: "Western"),
        FoodDatabaseItem(emoji: "🍟", name: "French Fries", carbs: 36, serving: "1 serving", category: "Western"),
        FoodDatabaseItem(emoji: "🥔", name: "Mashed Potato", carbs: 18, serving: "1 cup", category: "Western"),
        FoodDatabaseItem(emoji: "🥔", name: "Baked Potato", carbs: 26, serving: "1 medium", category: "Western"),
        FoodDatabaseItem(emoji: "🥤", name: "Cola", carbs: 39, serving: "1 can", category: "Western"),
        FoodDatabaseItem(emoji: "🍹", name: "Orange Juice", carbs: 26, serving: "1 cup", category: "Western"),
        FoodDatabaseItem(emoji: "🍯", name: "Smoothie", carbs: 35, serving: "1 cup", category: "Western"),
        FoodDatabaseItem(emoji: "🧋", name: "Milk Tea", carbs: 28, serving: "1 cup", category: "Western"),
        FoodDatabaseItem(emoji: "🍰", name: "Cake", carbs: 40, serving: "1 slice", category: "Western"),
        FoodDatabaseItem(emoji: "🍪", name: "Cookie", carbs: 18, serving: "1 piece", category: "Western"),
        FoodDatabaseItem(emoji: "🍩", name: "Donut", carbs: 30, serving: "1 piece", category: "Western"),
        FoodDatabaseItem(emoji: "🍫", name: "Chocolate Bar", carbs: 13, serving: "1 bar", category: "Western"),
        FoodDatabaseItem(emoji: "🍬", name: "Candy", carbs: 25, serving: "10 pieces", category: "Western"),
        FoodDatabaseItem(emoji: "🍌", name: "Banana", carbs: 27, serving: "1 medium", category: "Fruits"),
        FoodDatabaseItem(emoji: "🍎", name: "Apple", carbs: 25, serving: "1 medium", category: "Fruits"),
        FoodDatabaseItem(emoji: "🍊", name: "Orange", carbs: 15, serving: "1 medium", category: "Fruits"),
        FoodDatabaseItem(emoji: "🍇", name: "Grapes", carbs: 27, serving: "1 cup", category: "Fruits"),
        FoodDatabaseItem(emoji: "🍑", name: "Mango", carbs: 25, serving: "1 medium", category: "Fruits"),
        FoodDatabaseItem(emoji: "🍈", name: "Watermelon", carbs: 12, serving: "1 cup", category: "Fruits"),
        FoodDatabaseItem(emoji: "🫐", name: "Blueberries", carbs: 21, serving: "1 cup", category: "Fruits"),
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color(red: 0.98, green: 0.97, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                HStack {
                    Text("🍽️ Food Database")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Spacer()
                    
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color.gray.opacity(0.5))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                
                if let selected = selectedFood {
                    VStack(spacing: 20) {
                        Text(selected.emoji)
                            .font(.system(size: 64))
                        
                        Text(selected.name)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Carbs per serving:")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                                
                                Spacer()
                                
                                Text("\(selected.carbs * selectedPortionSize)g")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.blue)
                            }
                            
                            HStack {
                                Text("Serving size:")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                                
                                Spacer()
                                
                                Text(selected.serving)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                            }
                            
                            HStack(spacing: 12) {
                                Button(action: { if selectedPortionSize > 1 { selectedPortionSize -= 1 } }) {
                                    Text("−")
                                        .font(.system(size: 18, weight: .bold))
                                        .frame(width: 40, height: 40)
                                        .background(Color.gray.opacity(0.1))
                                        .cornerRadius(8)
                                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Text("\(selectedPortionSize)x")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                                    .frame(maxWidth: .infinity)
                                
                                Button(action: { selectedPortionSize += 1 }) {
                                    Text("+")
                                        .font(.system(size: 18, weight: .bold))
                                        .frame(width: 40, height: 40)
                                        .background(Color.blue)
                                        .cornerRadius(8)
                                        .foregroundColor(.white)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(20)
                        .background(Color.blue.opacity(0.08))
                        .cornerRadius(16)
                        
                        HStack(spacing: 12) {
                            Button(action: { selectedFood = nil }) {
                                Text("Back")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button(action: {
                                carbsConsumed += selected.carbs * selectedPortionSize
                                isPresented = false
                            }) {
                                Text("Add to Today")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color.green)
                                    .cornerRadius(12)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(24)
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(foodDatabase) { food in
                                Button(action: { selectedFood = food; selectedPortionSize = 1 }) {
                                    HStack(spacing: 16) {
                                        Text(food.emoji)
                                            .font(.system(size: 32))
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(food.name)
                                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                                            
                                            HStack(spacing: 8) {
                                                Text(food.serving)
                                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                                                
                                                Text("•")
                                                    .foregroundColor(Color.gray.opacity(0.5))
                                                
                                                Text(food.category)
                                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                                    .foregroundColor(Color.blue)
                                            }
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("\(food.carbs)g")
                                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                                .foregroundColor(.blue)
                                            
                                            Text("carbs")
                                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                                        }
                                    }
                                    .padding(16)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
        }
    }
}

// MARK: - Food Story Card
struct FoodStoryCard: View {
    let food: FoodItem
    let action: () -> Void
    
    var carbStory: String {
        if food.carbs < 15 {
            return "Low impact"
        } else if food.carbs < 30 {
            return "Moderate"
        } else {
            return "High impact"
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 70, height: 70)
                    
                    Text(food.emoji)
                        .font(.system(size: 36))
                }
                
                Text(food.name)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    .lineLimit(1)
                
                VStack(spacing: 4) {
                    Text("\(food.carbs)g")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                    
                    Text(carbStory)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.6, green: 0.65, blue: 0.75))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 130)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.blue.opacity(0.1), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Empowering Story Card
struct EmpoweringStoryCard: View {
    let glucoseLevel: Int
    
    var storyMessage: String {
        guard glucoseLevel > 0 else { return "Start tracking to discover your patterns" }
        
        if glucoseLevel > 180 {
            return "Your glucose is elevated. This is a moment to take control. Small actions compound into big results."
        } else if glucoseLevel > 140 {
            return "You're close to the safe zone. Consistency is key - each day builds your foundation."
        } else {
            return "You're in your zone. This is the power of consistency and smart choices."
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Text("✨")
                    .font(.system(size: 28))
                
                Text("Your Story")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(storyMessage)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.4, blue: 0.5))
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [Color.purple.opacity(0.08), Color.blue.opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.blue.opacity(0.15), lineWidth: 1)
                )
        )
    }
}

// MARK: - Glucose Story Sheet
struct GlucoseStorySheet: View {
    @Binding var glucoseValue: Int
    @Binding var previousGlucose: Int
    @Binding var isPresented: Bool
    @Binding var streak: Int
    let userName: String
    
    @State private var tempGlucose: String = ""
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color(red: 0.98, green: 0.97, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("What's your glucose right now?")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    .padding(.top, 40)
                
                TextField("Enter value", text: $tempGlucose)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    .multilineTextAlignment(.center)
                    .keyboardType(.numberPad)
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white)
                            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                    )
                
                Text("mg/dL")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                
                Spacer()
                
                Button(action: {
                    if let glucose = Int(tempGlucose), glucose > 0 {
                        previousGlucose = glucoseValue
                        glucoseValue = glucose
                        PulseLogStore.append(value: glucose)
                        if streak < 365 { streak += 1 }
                    }
                    isPresented = false
                }) {
                    Text("Continue")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(Color.blue)
                        .cornerRadius(16)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(tempGlucose.isEmpty)
                .opacity(tempGlucose.isEmpty ? 0.5 : 1.0)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 30)
        }
    }
}

#Preview {
    Text("DashboardView - FIXED - Ready to Use")
}
