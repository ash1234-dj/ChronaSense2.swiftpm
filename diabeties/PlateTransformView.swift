// FILE: PlateTransformView.swift
// PURPOSE: STEP 6 - Plate Transform Before/After (Diabetes Plate Method)
// FIXED: All syntax errors, proper closure handling

import SwiftUI

struct PlateTransformView: View {
    let selectedMode: HealthMode
    let userName: String
    let selectedFood: FoodItem
    @ObservedObject var router: AppRouter
    
    @State private var selectedFix: FixOption? = nil
    @State private var showBeforePlate = true
    @State private var animateTransform = false
    
    let fixOptions: [FixOption] = [
        FixOption(
            id: 1,
            title: "HALF PORTION",
            emoji: "✂️",
            description: "Cut carbs in half, add veggies",
            color: .green,
            strategy: .halfPortion
        ),
        FixOption(
            id: 2,
            title: "ADD PROTEIN",
            emoji: "🍗",
            description: "Balance with lean protein",
            color: .blue,
            strategy: .addProtein
        ),
        FixOption(
            id: 3,
            title: "DIABETES PLATE",
            emoji: "🥗",
            description: "Follow ADA Plate Method",
            color: .purple,
            strategy: .diabetesPlate
        )
    ]
    
    var body: some View {
        ZStack {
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
                    VStack(spacing: 12) {
                        Text("Choose Your Fix! 🛡️")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                        
                        Text("\(userName), here are 3 safe ways to enjoy \(selectedFood.name)")
                            .font(.system(size: 20, weight: .regular, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .padding(.top, 40)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20)
                    ], spacing: 20) {
                        ForEach(fixOptions) { option in
                            FixOptionCard(
                                option: option,
                                isSelected: selectedFix?.id == option.id,
                                action: {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        selectedFix = option
                                        showBeforePlate = true
                                        animateTransform = false
                                    }
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                                            showBeforePlate = false
                                            animateTransform = true
                                        }
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    if let fix = selectedFix {
                        PlateVisualization(
                            food: selectedFood,
                            fixOption: fix,
                            showBefore: showBeforePlate,
                            animate: animateTransform
                        )
                        .padding(.horizontal, 30)
                    }
                    
                    if selectedFix != nil {
                        VStack(spacing: 16) {
                            Button(action: {
                                withAnimation {
                                    router.navigateToVictory(food: selectedFood)
                                }
                            }) {
                                HStack(spacing: 12) {
                                    Text("APPLY FIX & CELEBRATE")
                                        .font(.system(size: 28, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 70)
                                .background(
                                    LinearGradient(
                                        colors: [Color.green, Color.green.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                                .shadow(color: Color.green.opacity(0.4), radius: 15, x: 0, y: 8)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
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
        }
    }
}

// MARK: - Models
struct FixOption: Identifiable {
    let id: Int
    let title: String
    let emoji: String
    let description: String
    let color: Color
    let strategy: FixStrategy
}

struct PlateComposition {
    let carbs: Int
    let protein: Int
    let veggies: Int
}

enum FixStrategy {
    case halfPortion
    case addProtein
    case diabetesPlate

    var carbReductionPercent: Int {
        switch self {
        case .halfPortion: return 50
        case .addProtein: return 30
        case .diabetesPlate: return 75
        }
    }

    var afterPlate: PlateComposition {
        switch self {
        case .halfPortion:
            return PlateComposition(carbs: 50, protein: 25, veggies: 25)
        case .addProtein:
            return PlateComposition(carbs: 70, protein: 20, veggies: 10)
        case .diabetesPlate:
            return PlateComposition(carbs: 25, protein: 25, veggies: 50)
        }
    }

    func adjustedCarbs(from original: Int) -> Int {
        guard original > 0 else { return 0 }
        let factor = Double(100 - carbReductionPercent) / 100.0
        return Int((Double(original) * factor).rounded(.toNearestOrAwayFromZero))
    }
}

// MARK: - Fix Option Card
struct FixOptionCard: View {
    let option: FixOption
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 16) {
                Text(option.emoji)
                    .font(.system(size: 50))
                
                Text(option.title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                    .multilineTextAlignment(.center)
                
                Text(option.description)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                HStack(spacing: 6) {
                    Text("-\(option.strategy.carbReductionPercent)%")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                    Text("carbs")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(option.color))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                isSelected ? option.color : Color.white.opacity(0.5),
                                lineWidth: isSelected ? 3 : 1.5
                            )
                    )
                    .shadow(color: .black.opacity(isSelected ? 0.12 : 0.06), radius: isSelected ? 16 : 8, x: 0, y: 4)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Plate Visualization
struct PlateVisualization: View {
    let food: FoodItem
    let fixOption: FixOption
    let showBefore: Bool
    let animate: Bool

    private var afterPlate: PlateComposition {
        fixOption.strategy.afterPlate
    }

    private var afterCarbs: Int {
        fixOption.strategy.adjustedCarbs(from: food.carbs)
    }

    private var carbsSaved: Int {
        max(0, food.carbs - afterCarbs)
    }
    
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text(showBefore ? "BEFORE ⚠️" : "AFTER ✅")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(showBefore ? .red : .green)
                
                Spacer()
                
                if !showBefore {
                    Text("SAFE FOR \(food.name.uppercased())")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                }
            }

            HStack(spacing: 8) {
                Text("\(food.carbs)g")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(showBefore ? .red : .orange)
                Image(systemName: "arrow.right")
                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                Text("\(afterCarbs)g")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.green)
                Text("(\(carbsSaved)g saved)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.green)
            }
            
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 350, height: 350)
                    .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
                
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 4)
                    .frame(width: 360, height: 360)
                
                if showBefore {
                    Circle()
                        .fill(Color.orange.opacity(0.7))
                        .frame(width: 300, height: 300)
                    
                    VStack(spacing: 8) {
                        Text(food.emoji)
                            .font(.system(size: 100))
                        
                        Text("100% CARBS • \(food.carbs)g")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                    }
                } else {
                    PlateSegments(composition: afterPlate, food: food)
                        .frame(width: 300, height: 300)
                        .opacity(animate ? 1.0 : 0.0)
                        .scaleEffect(animate ? 1.0 : 0.8)
                }
            }
            
            if !showBefore {
                HStack(spacing: 30) {
                    LegendItem(color: .green, label: "🥗 Veggies \(afterPlate.veggies)%")
                    LegendItem(color: .blue, label: "🍗 Protein \(afterPlate.protein)%")
                    LegendItem(color: .orange, label: "\(food.emoji) Carbs \(afterPlate.carbs)%")
                }
            }
        }
        .padding(30)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
    }
}

// MARK: - Plate Segments
struct PlateSegments: View {
    let composition: PlateComposition
    let food: FoodItem
    
    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0.0, to: CGFloat(composition.veggies) / 100.0)
                .fill(Color.green.opacity(0.7))
            
            Circle()
                .trim(from: CGFloat(composition.veggies) / 100.0,
                      to: CGFloat(composition.veggies + composition.protein) / 100.0)
                .fill(Color.blue.opacity(0.7))
            
            Circle()
                .trim(from: CGFloat(composition.veggies + composition.protein) / 100.0, to: 1.0)
                .fill(Color.orange.opacity(0.7))
            
            VStack(spacing: 12) {
                Text("🥗")
                    .font(.system(size: 40))
                    .offset(y: -60)
                
                Text("🍗")
                    .font(.system(size: 35))
                    .offset(x: 60, y: 20)
                
                Text(food.emoji)
                    .font(.system(size: 35))
                    .offset(x: -60, y: 20)
            }
        }
        .rotationEffect(.degrees(-90))
    }
}

// MARK: - Legend Item
struct LegendItem: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color.opacity(0.7))
                .frame(width: 16, height: 16)
            
            Text(label)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
        }
    }
}

// MARK: - Preview
struct PlateTransformView_Previews: PreviewProvider {
    static var previews: some View {
        Text("PlateTransformView - Run full app")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
