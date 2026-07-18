//
//  IntroView.swift
//  ChronaSense2
//
//  Created by Ashfaq ahmed on 25/01/26.
//

// FILE: IntroView.swift
// PURPOSE: STEP 1 - Intro screen where user selects health mode (Diabetes or Asthma)

import SwiftUI

struct IntroView: View {
    @ObservedObject var router: AppRouter
    @State private var selectedMode: HealthMode? = nil
    
    var body: some View {
        ZStack {
            // Beautiful gradient background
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
            
            VStack(spacing: 40) {
                Spacer()
                
                // Welcome Header
                VStack(spacing: 16) {
                    Text("ChronaSense")
                        .font(.system(size: 52, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                    
                    Text("Your Personal Health Guardian")
                        .font(.system(size: 22, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                }
                .padding(.top, 60)
                
                // Subtitle
                Text("Choose your health mode to get started")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                    .padding(.horizontal, 40)
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                // Health Mode Selection Cards
                VStack(spacing: 24) {
                    // Diabetes Card
                    ModeSelectionCard(
                        mode: .diabetes,
                        isSelected: selectedMode == .diabetes,
                        action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                selectedMode = .diabetes
                            }
                        }
                    )
                    
                    // Asthma Card
                    ModeSelectionCard(
                        mode: .asthma,
                        isSelected: selectedMode == .asthma,
                        action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                selectedMode = .asthma
                            }
                        }
                    )
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // Continue Button
                if selectedMode != nil {
                    Button(action: {
                        withAnimation {
                            router.navigateFromIntro(mode: selectedMode!)
                        }
                    }) {
                        HStack(spacing: 12) {
                            Text("GET STARTED")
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
                                colors: [selectedMode!.primaryColor, selectedMode!.secondaryColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: selectedMode!.primaryColor.opacity(0.4), radius: 15, x: 0, y: 8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 40)
                    .transition(.scale.combined(with: .opacity))
                }
                
                Spacer()
            }
        }
    }
}

// MARK: - Mode Selection Card
struct ModeSelectionCard: View {
    let mode: HealthMode
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 20) {
                // Emoji
                Text(mode.emoji)
                    .font(.system(size: 80))
                
                // Title
                Text(mode.rawValue)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                
                // Subtitle
                Text(mode.subtitle)
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                // Selection Indicator
                if isSelected {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(mode.primaryColor)
                        
                        Text("SELECTED")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(mode.primaryColor)
                    }
                    .padding(.top, 8)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(
                                isSelected ? mode.primaryColor : Color.white.opacity(0.5),
                                lineWidth: isSelected ? 3 : 1.5
                            )
                    )
                    .shadow(color: .black.opacity(isSelected ? 0.12 : 0.06), radius: isSelected ? 16 : 8, x: 0, y: 4)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
struct IntroView_Previews: PreviewProvider {
    static var previews: some View {
        IntroView(router: AppRouter())
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
