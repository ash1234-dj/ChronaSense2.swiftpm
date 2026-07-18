// FILE: FoodSelectionView.swift
// PURPOSE: STEP 3 - Food Drag Selection (Dribbble Style - Sandow/Gluco Track)
// FIXED: All syntax errors, proper closure handling

import SwiftUI

struct FoodSelectionView: View {
    let selectedMode: HealthMode
    let userName: String
    @ObservedObject var router: AppRouter
    
    @State private var selectedFoods: [FoodItem] = []
    @State private var draggedFood: FoodItem? = nil
    
    // Indian-focused food database
    let allFoods: [FoodItem] = [
        // Indian Foods
        FoodItem(name: "Rice", emoji: "🍚", carbs: 45, category: .indian),
        FoodItem(name: "Roti", emoji: "🫓", carbs: 15, category: .indian),
        FoodItem(name: "Dal", emoji: "🥘", carbs: 20, category: .indian),
        FoodItem(name: "Paratha", emoji: "🥙", carbs: 35, category: .indian),
        FoodItem(name: "Idli", emoji: "🍘", carbs: 12, category: .indian),
        FoodItem(name: "Dosa", emoji: "🌮", carbs: 28, category: .indian),
        
        // International
        FoodItem(name: "Pizza", emoji: "🍕", carbs: 40, category: .international),
        FoodItem(name: "Pasta", emoji: "🍝", carbs: 43, category: .international),
        FoodItem(name: "Burger", emoji: "🍔", carbs: 35, category: .international),
        
        // Snacks
        FoodItem(name: "Samosa", emoji: "🥟", carbs: 30, category: .snacks),
        FoodItem(name: "Pakora", emoji: "🍤", carbs: 25, category: .snacks),
        FoodItem(name: "Biscuit", emoji: "🍪", carbs: 20, category: .snacks),
        
        // Drinks
        FoodItem(name: "Lassi", emoji: "🥛", carbs: 28, category: .drinks),
        FoodItem(name: "Chai", emoji: "☕", carbs: 15, category: .drinks),
        FoodItem(name: "Juice", emoji: "🧃", carbs: 25, category: .drinks)
    ]
    
    var body: some View {
        ZStack {
            // Warm Peach to Cream Gradient (Food-friendly)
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
            
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 8) {
                    Text("Hey \(userName)! 👋")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                    
                    Text("Drag your favorite foods ( YOU HAVE TO PICK ANY 3 ) ")
                        .font(.system(size: 22, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                }
                .padding(.top, 40)
                
                // Food Grid (Dribbble Style)
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ForEach(allFoods) { food in
                            FoodCard(
                                food: food,
                                isSelected: selectedFoods.contains(food),
                                isDragging: draggedFood == food
                            ) {
                                toggleFood(food)
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                }
                
                // Selected Foods Tray (Bottom)
                if !selectedFoods.isEmpty {
                    VStack(spacing: 16) {
                        // Selection Summary
                        HStack {
                            Text("\(selectedFoods.count) FOODS SELECTED")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.5))
                            
                            Spacer()
                            
                            Button(action: {
                                selectedFoods.removeAll()
                            }) {
                                Text("CLEAR")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.red)
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        // Selected Food Pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(selectedFoods) { food in
                                    HStack(spacing: 8) {
                                        Text(food.emoji)
                                            .font(.system(size: 24))
                                        
                                        Text(food.name)
                                            .font(.system(size: 16, weight: .medium, design: .rounded))
                                            .foregroundColor(.white)
                                        
                                        Text("\(food.carbs)g")
                                            .font(.system(size: 14, weight: .bold, design: .rounded))
                                            .foregroundColor(.white.opacity(0.8))
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule()
                                            .fill(selectedMode.primaryColor)
                                    )
                                    .overlay(
                                        Capsule()
                                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                                    )
                                }
                            }
                            .padding(.horizontal, 30)
                        }
                    }
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: -5)
                    )
                }
                
                // Done Button
                Button(action: {
                    withAnimation {
                        router.navigateToDashboard(foods: selectedFoods)
                    }
                }) {
                    HStack(spacing: 12) {
                        Text("CONTINUE")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 70)
                    .background(
                        LinearGradient(
                            colors: [selectedMode.primaryColor, selectedMode.secondaryColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
                    .shadow(color: selectedMode.primaryColor.opacity(0.4), radius: 15, x: 0, y: 8)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 20)
                .disabled(selectedFoods.count < 3)
                .opacity(selectedFoods.count < 3 ? 0.5 : 1.0)
            }
        }
    }
    
    private func toggleFood(_ food: FoodItem) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if let index = selectedFoods.firstIndex(of: food) {
                selectedFoods.remove(at: index)
            } else {
                selectedFoods.append(food)
            }
        }
    }
}

// MARK: - Food Card Component (Dribbble Style)
struct FoodCard: View {
    let food: FoodItem
    let isSelected: Bool
    let isDragging: Bool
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
            .scaleEffect(isSelected ? 1.05 : (isDragging ? 0.95 : 1.0))
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isDragging)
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

// MARK: - Preview
struct FoodSelectionView_Previews: PreviewProvider {
    static var previews: some View {
        Text("FoodSelectionView Preview - Run full app to test")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
