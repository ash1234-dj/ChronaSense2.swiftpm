// FILE: SpikeChartView.swift
// PURPOSE: STEP 5 - Glucose Spike Chart Visualization (CGM Style)
// FIXED: Correct navigation to PlateTransformView with proper parameters

import SwiftUI
import Charts

// MARK: - Glucose Reading Model
struct GlucoseReading: Identifiable {
    let id = UUID()
    let time: Date
    let value: Int
    let food: String?
}

// MARK: - Spike Chart View
struct SpikeChartView: View {
    let selectedMode: HealthMode
    let userName: String
    let selectedFood: FoodItem
    @ObservedObject var router: AppRouter
    
    @State private var currentGlucose: Int = 140
    @State private var predictedSpike: Int = 180
    @State private var showWarning: Bool = true
    @State private var animateChart: Bool = false
    
    // Simulated glucose data over 2 hours after eating
    var glucoseData: [GlucoseReading] {
        let now = Date()
        return [
            GlucoseReading(time: now.addingTimeInterval(-3600), value: 120, food: nil),
            GlucoseReading(time: now.addingTimeInterval(-1800), value: 135, food: nil),
            GlucoseReading(time: now, value: currentGlucose, food: selectedFood.name),
            GlucoseReading(time: now.addingTimeInterval(1800), value: predictedSpike, food: nil),
            GlucoseReading(time: now.addingTimeInterval(3600), value: 155, food: nil),
            GlucoseReading(time: now.addingTimeInterval(5400), value: 145, food: nil),
            GlucoseReading(time: now.addingTimeInterval(7200), value: 140, food: nil)
        ]
    }
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.92, blue: 1.0),
                    Color(red: 0.98, green: 0.96, blue: 1.0),
                    Color(red: 1.0, green: 0.99, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 12) {
                        Text("\(userName), check this! ⚠️")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                        
                        Text("Predicted glucose spike")
                            .font(.system(size: 20, weight: .regular, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                    }
                    .padding(.top, 40)
                    
                    // Food Card
                    HStack(spacing: 16) {
                        Text(selectedFood.emoji)
                            .font(.system(size: 60))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(selectedFood.name)
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                            
                            HStack(spacing: 12) {
                                HStack(spacing: 4) {
                                    Text("\(selectedFood.carbs)")
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                    Text("g carbs")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                }
                                .foregroundColor(.orange)
                                
                                Text("→")
                                    .font(.system(size: 20))
                                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                                
                                HStack(spacing: 4) {
                                    Text("+\(predictedSpike - currentGlucose)")
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                    Text("mg/dL spike")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                }
                                .foregroundColor(.red)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                            )
                            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
                    )
                    .padding(.horizontal, 30)
                    
                    // Chart Card (Main Visualization)
                    VStack(spacing: 20) {
                        // Chart Title
                        HStack {
                            Text("Glucose Prediction")
                                .font(.system(size: 22, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                            
                            Spacer()
                            
                            Text("Next 2 hours")
                                .font(.system(size: 16, weight: .regular, design: .rounded))
                                .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                        }
                        
                        // Line Chart
                        Chart(glucoseData) { reading in
                            LineMark(
                                x: .value("Time", reading.time),
                                y: .value("Glucose", animateChart ? reading.value : 100)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.orange, Color.red.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .lineStyle(StrokeStyle(lineWidth: 4, lineCap: .round))
                            .interpolationMethod(.catmullRom)
                            
                            // Area fill under curve
                            AreaMark(
                                x: .value("Time", reading.time),
                                y: .value("Glucose", animateChart ? reading.value : 100)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.orange.opacity(0.3),
                                        Color.orange.opacity(0.1),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .interpolationMethod(.catmullRom)
                            
                            // Data points
                            PointMark(
                                x: .value("Time", reading.time),
                                y: .value("Glucose", animateChart ? reading.value : 100)
                            )
                            .foregroundStyle(reading.value > 160 ? Color.red : Color.orange)
                            .symbolSize(reading.food != nil ? 200 : 100)
                        }
                        .chartYScale(domain: 80...200)
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .hour, count: 1)) { value in
                                AxisValueLabel(format: .dateTime.hour())
                                    .font(.system(size: 14, design: .rounded))
                                    .foregroundStyle(Color(red: 0.5, green: 0.45, blue: 0.55))
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { value in
                                AxisValueLabel {
                                    if let intValue = value.as(Int.self) {
                                        Text("\(intValue)")
                                            .font(.system(size: 14, design: .rounded))
                                            .foregroundStyle(glucoseColor(intValue))
                                    }
                                }
                                AxisGridLine()
                                    .foregroundStyle(Color.gray.opacity(0.2))
                            }
                        }
                        .frame(height: 300)
                        .padding(.vertical, 20)
                        
                        // Zone Legend
                        HStack(spacing: 24) {
                            ZoneLegend(color: .green, label: "Safe", range: "70-140")
                            ZoneLegend(color: .orange, label: "Caution", range: "141-180")
                            ZoneLegend(color: .red, label: "High", range: ">180")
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
                            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
                    )
                    .padding(.horizontal, 30)
                    
                    // Warning Card
                    if showWarning {
                        WarningCard(
                            spike: predictedSpike - currentGlucose,
                            selectedFood: selectedFood
                        )
                        .padding(.horizontal, 30)
                    }
                    
                    // Action Buttons
                    VStack(spacing: 16) {
                        // View Fixes Button - FIXED NAVIGATION
                        NavigationButton(
                            title: "SEE FIXES",
                            subtitle: "3 safe options",
                            icon: "checkmark.shield.fill",
                            color: .green
                        ) {
                            withAnimation {
                                router.navigateToPlateTransform(food: selectedFood)
                            }
                        }
                        
                        // Back to Dashboard
                        Button(action: {
                            withAnimation {
                                router.backToDashboard()
                            }
                        }) {
                            Text("← Back to Dashboard")
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                                .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            // Calculate predicted spike based on carbs
            let spikeAmount = Int(Double(selectedFood.carbs) * 2.5)
            predictedSpike = min(currentGlucose + spikeAmount, 220)
            
            // Animate chart
            withAnimation(.easeInOut(duration: 1.5)) {
                animateChart = true
            }
        }
    }
    
    private func glucoseColor(_ value: Int) -> Color {
        switch value {
        case 70...140: return Color.green
        case 141...180: return Color.orange
        default: return Color.red
        }
    }
}

// MARK: - Zone Legend Component
struct ZoneLegend: View {
    let color: Color
    let label: String
    let range: String
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                
                Text(range)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
            }
        }
    }
}

// MARK: - Warning Card
struct WarningCard: View {
    let spike: Int
    let selectedFood: FoodItem
    
    var body: some View {
        HStack(spacing: 16) {
            Text("⚠️")
                .font(.system(size: 48))
            
            VStack(alignment: .leading, spacing: 8) {
                Text("HIGH SPIKE ALERT")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.red)
                
                Text("\(selectedFood.name) has \(selectedFood.carbs)g carbs = +\(spike) mg/dL spike")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                
                Text("This is HALF your daily carb budget!")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.red.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.red.opacity(0.3), lineWidth: 2)
                )
        )
    }
}

// MARK: - Navigation Button
struct NavigationButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.white)
            }
            .padding(24)
            .background(
                LinearGradient(
                    colors: [color, color.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(20)
            .shadow(color: color.opacity(0.4), radius: 15, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
struct SpikeChartView_Previews: PreviewProvider {
    static var previews: some View {
        Text("SpikeChartView Preview - Run full app to test")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
