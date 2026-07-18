import SwiftUI

struct VictoryScreen: View {
    let selectedMode: HealthMode
    let userName: String
    let selectedFood: FoodItem
    @ObservedObject var router: AppRouter
    
    // User Dashboard Data
    @AppStorage("userGlucoseLevel") private var currentGlucose: Int = 0
    @AppStorage("userCarbs") private var carbsConsumed: Int = 0
    @AppStorage("userCarbGoal") private var carbGoal: Int = 250
    @AppStorage("userStreak") private var streak: Int = 0
    
    @State private var badgeScale: [CGFloat] = [0, 0, 0, 0]
    @State private var progressValue: Double = 0.0
    @State private var pulsing = false
    @State private var showConfetti = false
    
    var glucoseStatus: String {
        switch currentGlucose {
        case 70...140: return "Safe Zone ✅"
        case 141...180: return "Caution Zone ⚠️"
        default: return "Alert Zone 🚨"
        }
    }
    
    var carbPercentage: Double {
        guard carbGoal > 0 else { return 0 }
        return min(Double(carbsConsumed) / Double(carbGoal) * 100, 100)
    }
    
    var joyIncrease: Int {
        min(Int(carbPercentage / 10), 10) // Up to 10% increase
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
                VStack(spacing: 32) {
                    Spacer().frame(height: 20)
                    
                    // CELEBRATION HEADER
                    celebrationHeader
                    
                    // ACHIEVEMENT BADGES
                    achievementBadges
                    
                    // GLUCOSE STATUS CARD
                    glucoseStatusCard
                    
                    // CARB TRACKING CIRCLE
                    carbTrackingCircle
                    
                    // STREAK MILESTONE
                    streakMilestoneCard
                    
                    // DYNAMIC ACHIEVEMENTS BASED ON USER DATA
                    dynamicAchievements
                    
                    // ACTION BUTTONS
                    actionButtons
                    
                    Spacer().frame(height: 40)
                }
            }
        }
        .onAppear {
            animateElements()
        }
    }
    
    // MARK: - Celebration Header
    private var celebrationHeader: some View {
        VStack(spacing: 24) {
            VStack(spacing: 0) {
                Text("🎉")
                    .font(.system(size: 80))
                    .scaleEffect(pulsing ? 1.3 : 1.0)
                
                Text("🎉")
                    .font(.system(size: 80))
                    .offset(y: -30)
                    .scaleEffect(pulsing ? 1.3 : 1.0)
            }
            
            VStack(spacing: 12) {
                Text("\(userName) WON!")
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                VStack(spacing: 8) {
                    Text("You made \(selectedFood.name) safe!")
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                    
                    HStack(spacing: 8) {
                        Text("Half portion:")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                        
                        Text("\(selectedFood.carbs / 2)g")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                    }
                }
            }
            .padding(.horizontal, 30)
        }
    }
    
    // MARK: - Achievement Badges
    private var achievementBadges: some View {
        VStack(spacing: 16) {
            AchievementBadgeEnhanced(
                emoji: "✅",
                title: "Safe Choice Made",
                subtitle: "\(selectedFood.name) mastered",
                badgeColor: Color(red: 1.0, green: 0.84, blue: 0.0),
                scale: badgeScale[0]
            )
            .scaleEffect(badgeScale[0])
            
            AchievementBadgeEnhanced(
                emoji: "🍽️",
                title: "Carb Management",
                subtitle: "\(Int(carbPercentage))% of daily goal",
                badgeColor: Color(red: 0.4, green: 0.8, blue: 0.4),
                scale: badgeScale[1]
            )
            .scaleEffect(badgeScale[1])
            
            AchievementBadgeEnhanced(
                emoji: "🔥",
                title: "Streak Milestone",
                subtitle: "\(streak) days in a row",
                badgeColor: Color(red: 1.0, green: 0.6, blue: 0.0),
                scale: badgeScale[2]
            )
            .scaleEffect(badgeScale[2])
            
            AchievementBadgeEnhanced(
                emoji: "💪",
                title: "Control Master",
                subtitle: "Managing your health actively",
                badgeColor: Color(red: 0.8, green: 0.4, blue: 1.0),
                scale: badgeScale[3]
            )
            .scaleEffect(badgeScale[3])
        }
        .padding(.horizontal, 30)
    }
    
    // MARK: - Glucose Status Card
    private var glucoseStatusCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("📊 Your Current Status")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                Spacer()
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Glucose Level")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    
                    HStack(spacing: 8) {
                        Text("\(currentGlucose)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(glucoseStatusColor)
                        
                        Text("mg/dL")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    Text("Status")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    
                    Text(glucoseStatus)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(glucoseStatusColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(glucoseStatusColor.opacity(0.15))
                        .cornerRadius(8)
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Carb Tracking Circle
    private var carbTrackingCircle: some View {
        VStack(spacing: 16) {
            Text("🥗 Daily Carb Intake")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 16)
                    .frame(width: 200, height: 200)
                
                Circle()
                    .trim(from: 0, to: min(progressValue, 1.0))
                    .stroke(
                        LinearGradient(
                            colors: carbPercentage > 100 ? [Color.red, Color.orange] : [Color.green, Color.blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 16, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.5), value: progressValue)
                
                VStack(spacing: 8) {
                    Text("\(Int(carbPercentage))%")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(carbPercentage > 100 ? Color.red : Color.green)
                    
                    VStack(spacing: 2) {
                        Text("\(carbsConsumed)g / \(carbGoal)g")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                        
                        Text(carbPercentage > 100 ? "Over budget" : "On track")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Streak Milestone Card
    private var streakMilestoneCard: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("🔥 Consistency Streak")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("You've tracked for \(streak) consecutive days!")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("\(streak)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.orange)
                    
                    Text("Days")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                }
            }
            
            // Streak Progress Bar
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.15))
                    .frame(height: 10)
                
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [Color.orange, Color.red], startPoint: .leading, endPoint: .trailing))
                    .frame(width: CGFloat(min(streak, 30)) / 30 * 280, height: 10)
                    .animation(.easeInOut(duration: 0.8), value: streak)
            }
            
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.orange)
                    Text("Keep it up!")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                }
                
                Spacer()
                
                if streak % 7 == 0 && streak > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow)
                        Text("Week milestone!")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color.orange)
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 30)
    }
    
    // MARK: - Dynamic Achievements
    private var dynamicAchievements: some View {
        VStack(spacing: 16) {
            Text("🏆 Your Achievements Today")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 30)
            
            VStack(spacing: 12) {
                // Achievement 1: Food Safety
                DynamicAchievementRow(
                    emoji: "🎯",
                    title: "Portion Control",
                    description: "Reduced \(selectedFood.name) by 50%",
                    icon: "checkmark.circle.fill",
                    iconColor: .green
                )
                
                // Achievement 2: Carb Management
                DynamicAchievementRow(
                    emoji: "📊",
                    title: "Carb Awareness",
                    description: "Tracking \(carbsConsumed)g of \(carbGoal)g daily limit",
                    icon: carbsConsumed <= carbGoal ? "checkmark.circle.fill" : "exclamationmark.circle.fill",
                    iconColor: carbsConsumed <= carbGoal ? .green : .orange
                )
                
                // Achievement 3: Streak
                DynamicAchievementRow(
                    emoji: "🔥",
                    title: "Commitment",
                    description: "\(streak) days of consistent tracking",
                    icon: "checkmark.circle.fill",
                    iconColor: .orange
                )
                
                // Achievement 4: Glucose Status
                DynamicAchievementRow(
                    emoji: glucoseStatusEmoji,
                    title: "Glucose Control",
                    description: "Currently at \(currentGlucose) mg/dL",
                    icon: "checkmark.circle.fill",
                    iconColor: glucoseStatusColor
                )
            }
            .padding(.horizontal, 30)
        }
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 16) {
            Button(action: {
                withAnimation {
                    router.navigateToPlanScreen(userName: userName, selectedFood: selectedFood)
                }
            }) {
                HStack(spacing: 16) {
                    Text("SEE MY PLAN")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.3, green: 0.8, blue: 0.4), Color(red: 0.2, green: 0.7, blue: 0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color(red: 0.3, green: 0.8, blue: 0.4).opacity(0.4), radius: 12, x: 0, y: 6)
            }
            .buttonStyle(PlainButtonStyle())
            
            Button(action: {
                withAnimation {
                    router.backToDashboard()
                }
            }) {
                Text("← Back to Dashboard")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.white)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 30)
    }
    
    // MARK: - Helper Computed Properties
    private var glucoseStatusColor: Color {
        switch currentGlucose {
        case 70...140: return .green
        case 141...180: return .orange
        default: return .red
        }
    }
    
    private var glucoseStatusEmoji: String {
        switch currentGlucose {
        case 70...140: return "✅"
        case 141...180: return "⚠️"
        default: return "🚨"
        }
    }
    
    // MARK: - Animations
    private func animateElements() {
        // Animate badges sequentially
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            badgeScale[0] = 1.0
        }
        
        for i in 1..<4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    badgeScale[i] = 1.0
                }
            }
        }
        
        // Animate progress circle
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeInOut(duration: 1.5)) {
                progressValue = min(carbPercentage / 100, 1.0)
            }
        }
        
        // Pulse celebration emoji
        withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
            pulsing = true
        }
        
        // Haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .heavy)
        impact.impactOccurred()
    }
}

// MARK: - Achievement Badge Component (Enhanced)
struct AchievementBadgeEnhanced: View {
    let emoji: String
    let title: String
    let subtitle: String
    let badgeColor: Color
    let scale: CGFloat
    
    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(badgeColor.opacity(0.2))
                    .frame(width: 90, height: 90)
                    .shadow(color: badgeColor.opacity(0.5), radius: 12, x: 0, y: 0)
                
                Text(emoji)
                    .font(.system(size: 48))
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(badgeColor.opacity(0.3), lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
    }
}

// MARK: - Dynamic Achievement Row
struct DynamicAchievementRow: View {
    let emoji: String
    let title: String
    let description: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Text(emoji)
                .font(.system(size: 32))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(description)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
            }
            
            Spacer()
            
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(iconColor)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(iconColor.opacity(0.2), lineWidth: 1.5)
                )
        )
    }
}

#Preview {
    VictoryScreen(
        selectedMode: .diabetes,
        userName: "Priya",
        selectedFood: FoodItem(name: "Rice", emoji: "🍚", carbs: 45, category: .indian),
        router: AppRouter()
    )
}
