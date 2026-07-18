// FILE: AsthmaTriggerSelectionView.swift
// PURPOSE: ASTHMA STEP 1 - Trigger Selection with Educational Cards
// FIXED: No duplicate AsthmaTrigger definition - uses SharedTypes

import SwiftUI

// MARK: - Explicit model aliases used by this view
// If these types live in a separate module, qualify them here, e.g. Models.AsthmaTrigger

typealias CS_AsthmaTrigger = AsthmaTrigger
typealias CSAsthmaSeverity = AsthmaSeverity

// MARK: - Asthma Trigger Selection View
struct AsthmaTriggerSelectionView: View {
    let selectedMode: HealthMode
    let userName: String
    @ObservedObject var router: AppRouter
    
    @State private var selectedTriggers: [CS_AsthmaTrigger] = []
    @State private var showingEducation: CS_AsthmaTrigger? = nil
    
    // Common asthma triggers database - uses shared AsthmaTrigger definition
    let allTriggers: [CS_AsthmaTrigger] = [
        // Environmental
        CS_AsthmaTrigger(
            name: "Pollen",
            emoji: "🌼",
            severity: .severe,
            category: .environmental,
            education: "Pollen particles enter lungs → Airways inflame → Breathing gets harder. Worst at 5-10 AM."
        ),
        CS_AsthmaTrigger(
            name: "Dust",
            emoji: "💨",
            severity: .moderate,
            category: .environmental,
            education: "Dust mites trigger immune response. Keep rooms clean and use air purifiers."
        ),
        CS_AsthmaTrigger(
            name: "Smoke",
            emoji: "🚬",
            severity: .severe,
            category: .environmental,
            education: "Smoke irritates airways directly. Avoid secondhand smoke and pollution areas."
        ),
        CS_AsthmaTrigger(
            name: "Pet Dander",
            emoji: "🐕",
            severity: .moderate,
            category: .allergen,
            education: "Animal proteins trigger allergies. Keep pets out of bedroom if possible."
        ),
        
        // Weather
        CS_AsthmaTrigger(
            name: "Cold Air",
            emoji: "❄️",
            severity: .moderate,
            category: .weather,
            education: "Cold air tightens airways. Wear a scarf over mouth in winter."
        ),
        CS_AsthmaTrigger(
            name: "Humidity",
            emoji: "💧",
            severity: .mild,
            category: .weather,
            education: "High humidity helps mold grow. Use dehumidifiers in damp areas."
        ),
        
        // Activity
        CS_AsthmaTrigger(
            name: "Exercise",
            emoji: "🏃",
            severity: .moderate,
            category: .activity,
            education: "Physical activity increases breathing rate. Use inhaler 15 min before exercise."
        ),
        CS_AsthmaTrigger(
            name: "Stress",
            emoji: "😰",
            severity: .moderate,
            category: .activity,
            education: "Anxiety can trigger symptoms. Practice breathing exercises daily."
        ),
        
        // Allergens
        CS_AsthmaTrigger(
            name: "Mold",
            emoji: "🍄",
            severity: .severe,
            category: .allergen,
            education: "Mold spores inflame lungs. Fix leaks and ventilate bathrooms well."
        ),
        CS_AsthmaTrigger(
            name: "Strong Odors",
            emoji: "🌸",
            severity: .mild,
            category: .environmental,
            education: "Perfumes and cleaners can irritate. Use fragrance-free products."
        )
    ]
    
    var body: some View {
        ZStack {
            // Soft blue-cyan gradient (asthma theme)
            LinearGradient(
                colors: [
                    Color(red: 0.92, green: 0.95, blue: 1.0),   // Light blue
                    Color(red: 0.96, green: 0.98, blue: 1.0),   // Almost white
                    Color(red: 0.95, green: 0.99, blue: 1.0)    // Cyan tint
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 8) {
                    Text("Hey \(userName)! 🌬️")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    
                    Text("Tap triggers you face")
                        .font(.system(size: 22, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                }
                .padding(.top, 40)
                
                // Trigger Grid
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ForEach(allTriggers, id: \.self.name) { (trigger: CS_AsthmaTrigger) in
                            TriggerCard(
                                trigger: trigger,
                                isSelected: selectedTriggers.contains(trigger)
                            ) {
                                toggleTrigger(trigger)
                            } onInfoTap: {
                                showingEducation = trigger
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                }
                
                // Selected Triggers Summary
                if !selectedTriggers.isEmpty {
                    VStack(spacing: 16) {
                        HStack {
                            Text("\(selectedTriggers.count) TRIGGERS SELECTED")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                            
                            Spacer()
                            
                            Button(action: { selectedTriggers.removeAll() }) {
                                Text("CLEAR")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.red)
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        // Selected Pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(selectedTriggers, id: \.self.name) { (trigger: CS_AsthmaTrigger) in
                                    HStack(spacing: 8) {
                                        Text(trigger.emoji)
                                            .font(.system(size: 24))
                                        
                                        Text(trigger.name)
                                            .font(.system(size: 16, weight: .medium, design: .rounded))
                                            .foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule()
                                            .fill(trigger.severity.color)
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
                
                // CONTINUE BUTTON - Routes to Asthma Dashboard
                Button(action: {
                    withAnimation {
                        router.updateAsthmaTriggers(selectedTriggers)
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
                            colors: [Color.blue, Color.cyan],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
                    .shadow(color: Color.blue.opacity(0.4), radius: 15, x: 0, y: 8)
                }
                .buttonStyle(SwiftUI.PlainButtonStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 20)
                .disabled(selectedTriggers.count < 2)
                .opacity(selectedTriggers.count < 2 ? 0.5 : 1.0)
            }
        }
        .sheet(item: $showingEducation) { (trigger: CS_AsthmaTrigger) in
            EducationalCard(trigger: trigger, isPresented: $showingEducation)
        }
    }
    
    private func toggleTrigger(_ trigger: CS_AsthmaTrigger) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if let index = selectedTriggers.firstIndex(of: trigger) {
                selectedTriggers.remove(at: index)
            } else {
                selectedTriggers.append(trigger)
            }
        }
    }
}

// MARK: - Trigger Card
struct TriggerCard: View {
    let trigger: CS_AsthmaTrigger
    let isSelected: Bool
    let action: () -> Void
    let onInfoTap: () -> Void
    
    var body: some View {
        Button(action: action as () -> Void) {
            VStack(spacing: 12) {
                // Info button
                HStack {
                    Spacer()
                    Button(action: onInfoTap) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.blue.opacity(0.7))
                    }
                    .buttonStyle(SwiftUI.PlainButtonStyle())
                }
                
                Text(trigger.emoji)
                    .font(.system(size: 45))
                
                Text(trigger.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                    .lineLimit(1)
                
                // Severity Badge
                Text(trigger.severity.rawValue.uppercased())
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(trigger.severity.color)
                    )
            }
            .frame(maxWidth: .infinity)
            .frame(height: 150)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isSelected ? trigger.severity.color : Color.white.opacity(0.5),
                                lineWidth: isSelected ? 3 : 1.5
                            )
                    )
                    .shadow(color: .black.opacity(isSelected ? 0.15 : 0.06), radius: isSelected ? 12 : 8, x: 0, y: 4)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(SwiftUI.PlainButtonStyle())
    }
}

// MARK: - Educational Card Sheet
struct EducationalCard: View {
    let trigger: CS_AsthmaTrigger
    @Binding var isPresented: CS_AsthmaTrigger?
    
    var body: some View {
        ZStack {
            Color(red: 0.92, green: 0.95, blue: 1.0)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text(trigger.emoji)
                    .font(.system(size: 80))
                
                Text("\(trigger.name) Explained")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(trigger.education)
                    .font(.system(size: 20, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                Button(action: { isPresented = nil }) {
                    Text("GOT IT!")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(trigger.severity.color)
                        .cornerRadius(16)
                }
                .buttonStyle(SwiftUI.PlainButtonStyle())
                .padding(.horizontal, 50)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Preview
struct AsthmaTriggerSelectionView_Previews: PreviewProvider {
    static var previews: some View {
        Text("AsthmaTriggerSelection - Run full app")
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}

