import SwiftUI

struct PlanScreen: View {
    let userName: String
    let selectedFood: FoodItem
    @ObservedObject var router: AppRouter
    
    // Live User Dashboard Data
    @AppStorage("userGlucoseLevel") private var currentGlucose: Int = 0
    @AppStorage("userCarbs") private var carbsConsumed: Int = 0
    @AppStorage("userCarbGoal") private var carbGoal: Int = 250
    @AppStorage("userStreak") private var streak: Int = 0
    @AppStorage("userStreakGoal") private var streakGoal: Int = 30
    @AppStorage("userSafeGlucoseMax") private var safeGlucoseMax: Int = 140
    
    @State private var showDetailedPlan = false
    @State private var animateProgress = false

    private struct MealSuggestion {
        let emoji: String
        let name: String
        let carbs: Int
        let description: String
    }
    
    var carbsRemaining: Int {
        max(0, carbGoal - carbsConsumed)
    }
    
    var carbPercentage: Double {
        guard carbGoal > 0 else { return 0 }
        return min(Double(carbsConsumed) / Double(carbGoal) * 100, 100)
    }
    
    var glucoseStatus: String {
        switch currentGlucose {
        case 70...140: return "Safe Zone ✅"
        case 141...180: return "Caution Zone ⚠️"
        default: return "Alert Zone 🚨"
        }
    }
    
    var glucoseStatusColor: Color {
        switch currentGlucose {
        case 70...140: return .green
        case 141...180: return .orange
        default: return .red
        }
    }

    private var nextMealIdeas: [MealSuggestion] {
        let baseIdeas: [MealSuggestion] = [
            MealSuggestion(emoji: "🥗", name: "Paneer Salad Bowl", carbs: 14, description: "Cucumber, lettuce and grilled paneer"),
            MealSuggestion(emoji: "🐟", name: "Lemon Fish Plate", carbs: 4, description: "Grilled fish with sauteed vegetables"),
            MealSuggestion(emoji: "🍳", name: "Egg Bhurji Wrap", carbs: 18, description: "Whole wheat wrap with egg bhurji"),
            MealSuggestion(emoji: "🥣", name: "Moong Soup", carbs: 12, description: "Light lentil soup with spinach"),
            MealSuggestion(emoji: "🍗", name: "Tandoori Chicken", carbs: 3, description: "Lean protein with salad side"),
            MealSuggestion(emoji: "🥬", name: "Stir-Fry Veggies", carbs: 10, description: "Mixed veggies with tofu cubes"),
            MealSuggestion(emoji: "🫓", name: "Millet Roti Combo", carbs: 22, description: "1 millet roti with sabzi"),
            MealSuggestion(emoji: "🥑", name: "Avocado Chaat", carbs: 11, description: "Avocado, onion, tomato and lemon"),
            MealSuggestion(emoji: "🍲", name: "Chana Bowl", carbs: 20, description: "Portioned chickpeas with raw veggies"),
            MealSuggestion(emoji: "🍄", name: "Mushroom Saute", carbs: 8, description: "Garlic mushrooms and steamed beans"),
            MealSuggestion(emoji: "🥛", name: "Greek Yogurt Mix", carbs: 9, description: "Unsweetened yogurt with nuts"),
            MealSuggestion(emoji: "🍤", name: "Prawn Veg Skillet", carbs: 6, description: "Prawns tossed with peppers"),
            MealSuggestion(emoji: "🍛", name: "Quinoa Khichdi", carbs: 24, description: "Portion-controlled quinoa and dal"),
            MealSuggestion(emoji: "🍜", name: "Clear Veg Soup", carbs: 7, description: "Low-carb broth with vegetables"),
            MealSuggestion(emoji: "🥒", name: "Cucumber Roll-Ups", carbs: 5, description: "Cucumber wraps with hummus")
        ]

        guard !baseIdeas.isEmpty else { return [] }
        let seed = selectedFood.name.unicodeScalars.map { Int($0.value) }.reduce(selectedFood.carbs * 31, +)
        let offset = seed % baseIdeas.count
        let step = (selectedFood.category == .indian ? 5 : selectedFood.category == .international ? 4 : selectedFood.category == .snacks ? 6 : 7)

        var ideas: [MealSuggestion] = []
        var index = offset
        while ideas.count < 3 {
            let candidate = baseIdeas[index]
            if !ideas.contains(where: { $0.name == candidate.name }) {
                ideas.append(candidate)
            }
            index = (index + step) % baseIdeas.count
        }
        return ideas
    }

    private var safeGlucoseProgress: Double {
        guard currentGlucose > 0, safeGlucoseMax > 0 else { return 0 }
        return min(Double(currentGlucose) / Double(safeGlucoseMax), 1.0)
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.85, green: 0.95, blue: 1.0),
                    Color(red: 0.90, green: 0.98, blue: 0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 28) {
                    Spacer().frame(height: 20)
                    
                    // HEADER
                    headerSection
                    
                    // TODAY'S FOOD CHOICE CARD
                    todaysFoodCard
                    
                    // CURRENT METRICS DASHBOARD
                    metricsGrid
                    
                    // CARB INTELLIGENCE CARD
                    carbIntelligenceCard
                    
                    // PERSONALIZED RECOMMENDATIONS
                    recommendationsCard
                    
                    // NEXT MEAL PLANNING
                    nextMealCard
                    
                    // DAILY GOALS PROGRESS
                    dailyGoalsProgressCard
                    
                    // ACTION BUTTONS
                    actionButtons
                    
                    Spacer().frame(height: 40)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                animateProgress = true
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            Text("📋 \(userName)'s Tomorrow")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
            
            Text("Your personalized eating plan & progress")
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
        }
        .padding(.horizontal, 30)
    }
    
    // MARK: - Today's Food Card
    private var todaysFoodCard: some View {
        VStack(spacing: 20) {
            HStack {
                Text("🍽️ Today's Safe Food Choice")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                Spacer()
            }
            
            // Food Transformation Card
            HStack(spacing: 20) {
                VStack(alignment: .center, spacing: 12) {
                    Text(selectedFood.emoji)
                        .font(.system(size: 56))
                    
                    Text(selectedFood.name)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("\(selectedFood.carbs)g")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.orange)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Color.orange.opacity(0.08))
                .cornerRadius(16)
                
                VStack(spacing: 16) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.green)
                    
                    Text("Half\nPortion")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                        .multilineTextAlignment(.center)
                }
                
                VStack(alignment: .center, spacing: 12) {
                    Text(selectedFood.emoji)
                        .font(.system(size: 48))
                        .opacity(0.5)
                    
                    Text(selectedFood.name)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("\(selectedFood.carbs / 2)g")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Color.green.opacity(0.08))
                .cornerRadius(16)
            }
            
            // Why This Works
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.green)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Safe Choice")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("Half portion reduces glucose spike risk by 50%")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color.green.opacity(0.08))
            .cornerRadius(12)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Metrics Grid
    private var metricsGrid: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                MetricCard(
                    emoji: "🌡️",
                    label: "Glucose",
                    value: "\(currentGlucose)",
                    unit: "mg/dL",
                    status: glucoseStatus,
                    color: glucoseStatusColor
                )
                
                MetricCard(
                    emoji: "🍽️",
                    label: "Carbs Used",
                    value: "\(carbsConsumed)",
                    unit: "g",
                    status: carbPercentage > 100 ? "Over" : "On track",
                    color: carbPercentage > 100 ? .red : .blue
                )
            }
            
            HStack(spacing: 16) {
                MetricCard(
                    emoji: "🎯",
                    label: "Daily Goal",
                    value: "\(carbGoal)",
                    unit: "g",
                    status: "Target",
                    color: .purple
                )
                
                MetricCard(
                    emoji: "🔥",
                    label: "Streak",
                    value: "\(streak)",
                    unit: "days",
                    status: "Days running",
                    color: .orange
                )
            }
        }
        .padding(.horizontal, 30)
    }
    
    // MARK: - Carb Intelligence Card
    private var carbIntelligenceCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("🧠 Carb Intelligence")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                Spacer()
            }
            
            // Carb Percentage
            VStack(spacing: 12) {
                HStack {
                    Text("Daily Budget")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    
                    Spacer()
                    
                    Text("\(carbsRemaining)g remaining")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(carbsRemaining < 50 ? .orange : .green)
                }
                
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 16)
                    
                    if animateProgress {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(
                                    colors: carbPercentage > 100 ? [Color.red, Color.orange] : [Color.green, Color.blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: min(CGFloat(carbPercentage) / 100 * 280, 280), height: 16)
                            .animation(.easeInOut(duration: 1.2), value: animateProgress)
                    }
                }
            }
            
            // Carb Insights
            VStack(spacing: 12) {
                PlanCarbInsightRow(
                    emoji: "📊",
                    title: "Budget Status",
                    description: carbPercentage > 100 ? "Over by \(Int(carbPercentage - 100))%" : "\(Int(100 - carbPercentage))% remaining"
                )
                
                PlanCarbInsightRow(
                    emoji: "⏰",
                    title: "Recommended Intake",
                    description: "Max \(carbGoal)g daily"
                )
                
                PlanCarbInsightRow(
                    emoji: "🎯",
                    title: "Safe Portion",
                    description: "Half of \(selectedFood.name) = \(selectedFood.carbs / 2)g"
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Recommendations Card
    private var recommendationsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("💡 Smart Recommendations")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                Spacer()
            }
            
            VStack(spacing: 12) {
                PlanRecommendationItem(
                    emoji: "🥗",
                    title: "Pair with Veggies",
                    description: "Add low-carb vegetables to slow glucose absorption"
                )
                
                PlanRecommendationItem(
                    emoji: "💧",
                    title: "Stay Hydrated",
                    description: "Drink water throughout the day for better glucose control"
                )
                
                PlanRecommendationItem(
                    emoji: "🚶",
                    title: "Light Activity",
                    description: "15-minute walk after meals helps manage blood sugar"
                )
                
                PlanRecommendationItem(
                    emoji: "⏰",
                    title: "Timing Matters",
                    description: "Eat at consistent times for better glucose stability"
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Next Meal Card
    private var nextMealCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("🍽️ Next Meal Ideas")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                Spacer()
            }
            
            VStack(spacing: 12) {
                ForEach(Array(nextMealIdeas.enumerated()), id: \.offset) { _, idea in
                    PlanMealIdea(
                        emoji: idea.emoji,
                        name: idea.name,
                        carbs: idea.carbs,
                        description: idea.description
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Daily Goals Progress
    private var dailyGoalsProgressCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("🏆 Your Goals")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                Spacer()
            }
            
            VStack(spacing: 12) {
                PlanGoalRow(
                    title: "Maintain Streak",
                    progress: streakGoal > 0 ? Double(streak) / Double(streakGoal) : 0,
                    current: streak,
                    total: streakGoal,
                    unit: "days",
                    icon: "🔥"
                )
                
                PlanGoalRow(
                    title: "Stay Within Budget",
                    progress: min(carbPercentage / 100.0, 1.0),
                    current: carbsConsumed,
                    total: carbGoal,
                    unit: "g carbs",
                    icon: "🎯"
                )
                
                PlanGoalRow(
                    title: "Safe Glucose",
                    progress: safeGlucoseProgress,
                    current: currentGlucose,
                    total: safeGlucoseMax,
                    unit: "mg/dL",
                    icon: "✅"
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 16) {
            Button(action: {
                withAnimation {
                    router.backToDashboard()
                }
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                    
                    Text("Back to Dashboard")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.2, green: 0.5, blue: 1.0), Color(red: 0.1, green: 0.4, blue: 0.9)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color(red: 0.2, green: 0.5, blue: 1.0).opacity(0.4), radius: 12, x: 0, y: 6)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 30)
    }
}

// MARK: - Supporting Components

struct MetricCard: View {
    let emoji: String
    let label: String
    let value: String
    let unit: String
    let status: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(emoji)
                    .font(.system(size: 20))
                
                Text(label)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                
                Spacer()
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                Text(unit)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
            
            Text(status)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(color.opacity(0.15))
                .cornerRadius(6)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.2), lineWidth: 1.5))
    }
}

struct PlanCarbInsightRow: View {
    let emoji: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(emoji)
                .font(.system(size: 20))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(description)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.gray.opacity(0.04))
        .cornerRadius(10)
    }
}

struct PlanRecommendationItem: View {
    let emoji: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(emoji)
                .font(.system(size: 28))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(description)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.blue.opacity(0.06))
        .cornerRadius(12)
    }
}

struct PlanMealIdea: View {
    let emoji: String
    let name: String
    let carbs: Int
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Text(emoji)
                .font(.system(size: 32))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(description)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(carbs)g")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.green)
                
                Text("carbs")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.1), lineWidth: 1))
    }
}

struct PlanGoalRow: View {
    let title: String
    let progress: Double
    let current: Int
    let total: Int
    let unit: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Text(icon)
                    .font(.system(size: 20))
                
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Spacer()
                
                Text("\(current) / \(total) \(unit)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
            
            ZStack(alignment: .leading) {
                GeometryReader { geometry in
                    let clampedProgress = max(0, min(progress, 1))
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 8)
                        .overlay(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: clampedProgress > 0.8 ? [Color.green, Color.blue] : [Color.orange, Color.yellow],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: clampedProgress * geometry.size.width, height: 8)
                                .animation(.easeInOut(duration: 0.8), value: progress)
                        }
                }
                .frame(height: 8)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.1), lineWidth: 1))
    }
}

#Preview {
    PlanScreen(
        userName: "Priya",
        selectedFood: FoodItem(name: "Rice", emoji: "🍚", carbs: 45, category: .indian),
        router: AppRouter()
    )
}
