//
//  AsthmaPlanScreen.swift
//  ChronaSense2
//
//  Created by Ashfaq ahmed on 29/01/26.
//

// FILE: AsthmaPlanScreen.swift
// PURPOSE: ASTHMA STEP 6 - Weekly Plan with Streak Ring Animation + PDF Export
// ANIMATION #6: Streak progress ring fill

import SwiftUI

struct AsthmaPlanScreen: View {
    let selectedMode: HealthMode
    let userName: String
    let selectedTriggers: [AsthmaTrigger]
    @ObservedObject var router: AppRouter
    
    // Animation states
    @State private var streakProgress: CGFloat = 0
    @State private var showContent: Bool = false
    @State private var selectedDay: WeekDay? = nil
    @State private var showPDFExport: Bool = false
    
    // Mock data
    @State private var currentStreak: Int = 8
    @State private var totalBreaths: Int = 142
    @State private var weeklyGoal: Int = 30
    @State private var peakFlowHistory: [PeakFlowEntry] = []
    
    var body: some View {
        ZStack {
            // Soft gradient background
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
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(userName)'s Plan 📋")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                            
                            Text("Your personalized breathing schedule")
                                .font(.system(size: 20, weight: .regular, design: .rounded))
                                .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                        }
                        
                        Spacer()
                        
                        // PDF Export Button
                        Button(action: {
                            showPDFExport = true
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "doc.text.fill")
                                    .font(.system(size: 20))
                                
                                Text("EXPORT PDF")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: .purple.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 40)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : -20)
                    
                    // ANIMATION #6: Streak Progress Ring
                    StreakProgressCard(
                        currentStreak: currentStreak,
                        weeklyGoal: weeklyGoal,
                        progress: streakProgress
                    )
                    .padding(.horizontal, 30)
                    
                    // Weekly Schedule
                    WeeklyScheduleCard(
                        selectedDay: $selectedDay,
                        triggers: selectedTriggers
                    )
                    .padding(.horizontal, 30)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 20)
                    
                    // Peak Flow Trends
                    PeakFlowTrendsCard(
                        history: peakFlowHistory
                    )
                    .padding(.horizontal, 30)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 20)
                    
                    // Safe Activities Grid
                    SafeActivitiesCard(
                        triggers: selectedTriggers
                    )
                    .padding(.horizontal, 30)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 20)
                    
                    // Quick Tips
                    QuickTipsCard(
                        triggers: selectedTriggers
                    )
                    .padding(.horizontal, 30)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 20)
                    
                    // Action Buttons
                    HStack(spacing: 16) {
                        Button(action: {
                            withAnimation {
                                router.backToDashboard()
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "house.fill")
                                    .font(.system(size: 24))
                                
                                Text("DASHBOARD")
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
                        
                        Button(action: {
                            withAnimation {
                                router.navigateToBreathingExercise(trigger: nil)
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "wind")
                                    .font(.system(size: 24))
                                
                                Text("BREATHE NOW")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                LinearGradient(
                                    colors: [.green, Color(.sRGB, red: 0.2, green: 0.7, blue: 0.4)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                    .opacity(showContent ? 1 : 0)
                }
            }
        }
        .onAppear {
            generateMockData()
            animateContent()
        }
        .sheet(isPresented: $showPDFExport) {
            PDFExportView(
                userName: userName,
                triggers: selectedTriggers,
                streak: currentStreak,
                totalBreaths: totalBreaths,
                peakFlowHistory: peakFlowHistory
            )
        }
    }
    
    // MARK: - Animation Trigger
    private func animateContent() {
        // Streak ring fills
        withAnimation(.easeInOut(duration: 2.0).delay(0.3)) {
            streakProgress = CGFloat(currentStreak) / CGFloat(weeklyGoal)
        }
        
        // Content fades in
        withAnimation(.easeOut(duration: 0.8).delay(0.5)) {
            showContent = true
        }
    }
    
    // MARK: - Mock Data Generator
    private func generateMockData() {
        let dates = (0..<7).map { Date().addingTimeInterval(TimeInterval(-$0 * 86400)) }
        peakFlowHistory = dates.map { date in
            PeakFlowEntry(
                date: date,
                value: Int.random(in: 350...450),
                zone: [.green, .yellow, .green, .green, .yellow, .green, .green].randomElement() ?? .green
            )
        }.reversed()
    }
}

// MARK: - Streak Progress Card (ANIMATION #6)
struct StreakProgressCard: View {
    let currentStreak: Int
    let weeklyGoal: Int
    let progress: CGFloat
    
    var body: some View {
        VStack(spacing: 24) {
            Text("🔥 YOUR PROGRESS")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            
            HStack(spacing: 40) {
                // Streak Ring (ANIMATION)
                ZStack {
                    // Background ring
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                        .frame(width: 220, height: 220)
                    
                    // Progress ring
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            LinearGradient(
                                colors: [.green, .yellow, .orange, .red],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 20, lineCap: .round)
                        )
                        .frame(width: 220, height: 220)
                        .rotationEffect(.degrees(-90))
                    
                    // Center content
                    VStack(spacing: 8) {
                        Text("🔥")
                            .font(.system(size: 48))
                        
                        Text("\(currentStreak)")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                        
                        Text("SAFE DAYS")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                    }
                }
                
                // Stats Grid
                VStack(spacing: 20) {
                    StatRow(icon: "🎯", label: "Weekly Goal", value: "\(weeklyGoal) days")
                    StatRow(icon: "📈", label: "Progress", value: "\(Int(progress * 100))%")
                    StatRow(icon: "⭐", label: "Keep Going!", value: "\(weeklyGoal - currentStreak) days left")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(30)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
    }
}

struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 32))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.5, green: 0.55, blue: 0.65))
                
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            }
        }
    }
}

// MARK: - Weekly Schedule Card
struct WeeklyScheduleCard: View {
    @Binding var selectedDay: WeekDay?
    let triggers: [AsthmaTrigger]
    
    let days: [WeekDay] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("📅 WEEKLY SCHEDULE")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            
            VStack(spacing: 12) {
                ForEach(days, id: \.self) { day in
                    DayScheduleRow(
                        day: day,
                        isToday: day == .monday,
                        breathingTime: "7:00 AM",
                        exerciseRecommended: day.isExerciseDay
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
    }
}

struct DayScheduleRow: View {
    let day: WeekDay
    let isToday: Bool
    let breathingTime: String
    let exerciseRecommended: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Day badge
            Text(day.emoji)
                .font(.system(size: 28))
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(day.rawValue)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                    
                    if isToday {
                        Text("TODAY")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.green))
                    }
                }
                
                Text("🌬️ Breathing: \(breathingTime)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
            }
            
            Spacer()
            
            if exerciseRecommended {
                VStack(spacing: 4) {
                    Text("🏃")
                        .font(.system(size: 24))
                    
                    Text("Safe")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.green)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isToday ? Color.green.opacity(0.1) : Color.white.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isToday ? Color.green.opacity(0.3) : Color.clear, lineWidth: 2)
                )
        )
    }
}

enum WeekDay: String, CaseIterable {
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"
    
    var emoji: String {
        switch self {
        case .monday: return "🌟"
        case .tuesday: return "💪"
        case .wednesday: return "🌈"
        case .thursday: return "⚡"
        case .friday: return "🎉"
        case .saturday: return "🏖️"
        case .sunday: return "😌"
        }
    }
    
    var isExerciseDay: Bool {
        return [.tuesday, .thursday, .saturday].contains(self)
    }
}

// MARK: - Peak Flow Trends Card
struct PeakFlowTrendsCard: View {
    let history: [PeakFlowEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("📊 PEAK FLOW TRENDS")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            
            if history.isEmpty {
                Text("Start logging peak flow to see trends")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(.sRGB, red: 0.5, green: 0.55, blue: 0.65))
                    .frame(height: 150)
            } else {
                // Simple bar chart
                HStack(alignment: .bottom, spacing: 12) {
                    ForEach(history) { entry in
                        VStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(entry.zone.color)
                                .frame(width: 40, height: CGFloat(entry.value) / 2.5)
                            
                            Text(entry.date.formatted(.dateTime.weekday(.abbreviated)))
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(Color(.sRGB, red: 0.5, green: 0.55, blue: 0.65))
                        }
                    }
                }
                .frame(height: 200)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
    }
}

struct PeakFlowEntry: Identifiable {
    let id = UUID()
    let date: Date
    let value: Int
    let zone: AsthmaZone

    init(date: Date, value: Int, zone: AsthmaZone) {
        self.date = date
        self.value = value
        self.zone = zone
    }
}

enum AsthmaZone {
    case green, yellow, red
    
    var color: Color {
        switch self {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .red
        }
    }
}

// MARK: - Safe Activities Card
struct SafeActivitiesCard: View {
    let triggers: [AsthmaTrigger]
    
    var safeActivities: [SafeActivity] {
        // Logic: Recommend activities that avoid user's triggers
        let hasPollenTrigger = triggers.contains { $0.name == "Pollen" }
        let hasExerciseTrigger = triggers.contains { $0.name == "Exercise" }
        
        if hasPollenTrigger {
            return [
                SafeActivity(icon: "🏊", name: "Indoor Swimming", reason: "Controlled humidity"),
                SafeActivity(icon: "🧘", name: "Yoga", reason: "Gentle breathing"),
                SafeActivity(icon: "🎮", name: "Gaming", reason: "Low exertion")
            ]
        } else if hasExerciseTrigger {
            return [
                SafeActivity(icon: "🚶", name: "Walking", reason: "Low intensity"),
                SafeActivity(icon: "📚", name: "Reading", reason: "Relaxing"),
                SafeActivity(icon: "🎨", name: "Art & Crafts", reason: "Creative calm")
            ]
        } else {
            return [
                SafeActivity(icon: "🏃", name: "Jogging", reason: "Cardio boost"),
                SafeActivity(icon: "🚴", name: "Cycling", reason: "Outdoor fun"),
                SafeActivity(icon: "⚽", name: "Sports", reason: "Team play")
            ]
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("✅ SAFE ACTIVITIES TODAY")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            
            VStack(spacing: 12) {
                ForEach(safeActivities) { activity in
                    HStack(spacing: 16) {
                        Text(activity.icon)
                            .font(.system(size: 36))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(activity.name)
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                            
                            Text(activity.reason)
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundColor(Color(.sRGB, red: 0.5, green: 0.55, blue: 0.65))
                        }
                        
                        Spacer()
                        
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.green)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.green.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.green.opacity(0.3), lineWidth: 1.5)
                            )
                    )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
    }
}

struct SafeActivity: Identifiable {
    let id = UUID()
    let icon: String
    let name: String
    let reason: String
}

// MARK: - Quick Tips Card
struct QuickTipsCard: View {
    let triggers: [AsthmaTrigger]
    
    var tips: [String] {
        var tipsList = ["Take your inhaler 15 min before exercise"]
        
        if triggers.contains(where: { $0.name == "Pollen" }) {
            tipsList.append("Check pollen count daily at 6 AM")
        }
        
        if triggers.contains(where: { $0.name == "Cold Air" }) {
            tipsList.append("Wear a scarf over your mouth in winter")
        }
        
        tipsList.append("Practice breathing exercises every morning")
        
        return tipsList
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("💡 QUICK TIPS")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
            
            VStack(spacing: 12) {
                ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1).")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                        
                        Text(tip)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(Color(.sRGB, red: 0.3, green: 0.4, blue: 0.5))
                        
                        Spacer()
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
    }
}

// MARK: - PDF Export View
struct PDFExportView: View {
    let userName: String
    let triggers: [AsthmaTrigger]
    let streak: Int
    let totalBreaths: Int
    let peakFlowHistory: [PeakFlowEntry]
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color(.sRGB, red: 0.95, green: 0.97, blue: 1.0)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color(.sRGB, red: 0.5, green: 0.55, blue: 0.65))
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.top, 20)
                
                // PDF Preview
                VStack(spacing: 24) {
                    Text("📄")
                        .font(.system(size: 80))
                    
                    Text("Medical Report Ready")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("Report for \(userName)")
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
                    
                    // Report Summary
                    VStack(alignment: .leading, spacing: 16) {
                        ReportRow(label: "Safe Days Streak", value: "\(streak) days")
                        ReportRow(label: "Total Breathing Exercises", value: "\(totalBreaths)")
                        ReportRow(label: "Identified Triggers", value: "\(triggers.count)")
                        ReportRow(label: "Peak Flow Entries", value: "\(peakFlowHistory.count)")
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
                    )
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // Export Buttons
                VStack(spacing: 16) {
                    Button(action: {
                        // TODO: Generate PDF
                        print("Exporting PDF for doctor...")
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.down.doc.fill")
                                .font(.system(size: 24))
                            
                            Text("DOWNLOAD PDF")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 70)
                        .background(
                            LinearGradient(
                                colors: [.purple, .pink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: .purple.opacity(0.4), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Button(action: {
                        // TODO: Share PDF
                        print("Sharing PDF...")
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 24))
                            
                            Text("SHARE WITH DOCTOR")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 70)
                        .background(
                            LinearGradient(
                                colors: [.blue, .cyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: .blue.opacity(0.4), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
    }
}

struct ReportRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.4, green: 0.5, blue: 0.6))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color(.sRGB, red: 0.2, green: 0.3, blue: 0.5))
        }
    }
}

// MARK: - Preview
struct AsthmaPlanScreen_Previews: PreviewProvider {
    static var previews: some View {
        Text("AsthmaPlanScreen - Run full app")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
