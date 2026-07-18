// FILE: OnboardingView.swift
// PURPOSE: Premium professional onboarding with skip option
// FEATURES: Multi-page onboarding, smooth animations, skip button
// QUALITY: Production-grade, WWDC-ready, beautiful design

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage: Int = 0
    @State private var pageOpacity: Double = 0
    @State private var pageScale: CGFloat = 0.95
    
    @ObservedObject var router: AppRouter
    
    let onboardingPages: [OnboardingPageModel] = [
        OnboardingPageModel(
            icon: "🫁",
            title: "Track Your Health",
            subtitle: "Effortlessly",
            description: "Monitor your asthma symptoms, triggers, and medications in real-time. Stay on top of your health with smart reminders.",
            gradient: [Color(red: 0.3, green: 0.6, blue: 1.0), Color(red: 0.2, green: 0.5, blue: 0.9)],
            illustrationBg: Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.1)
        ),
        OnboardingPageModel(
            icon: "🩺",
            title: "Personalized Insights",
            subtitle: "Just for You",
            description: "Get daily meal recommendations and glucose tracking tailored to your diabetes management goals and lifestyle.",
            gradient: [Color(red: 0.8, green: 0.3, blue: 0.5), Color(red: 0.7, green: 0.2, blue: 0.4)],
            illustrationBg: Color(red: 0.8, green: 0.3, blue: 0.5).opacity(0.1)
        ),
        OnboardingPageModel(
            icon: "💡",
            title: "Stay Motivated",
            subtitle: "& Informed",
            description: "Receive personalized tips, articles, and achievements to keep you motivated on your health journey every single day.",
            gradient: [Color(red: 1.0, green: 0.7, blue: 0.2), Color(red: 0.9, green: 0.6, blue: 0.1)],
            illustrationBg: Color(red: 1.0, green: 0.7, blue: 0.2).opacity(0.1)
        ),
        OnboardingPageModel(
            icon: "🌟",
            title: "Your Health, Your Way",
            subtitle: "Empowered",
            description: "ChronaSense is designed specifically for asthma and diabetes patients. Take control of your health journey today.",
            gradient: [Color(red: 0.4, green: 0.85, blue: 0.6), Color(red: 0.3, green: 0.75, blue: 0.5)],
            illustrationBg: Color(red: 0.4, green: 0.85, blue: 0.6).opacity(0.1)
        )
    ]
    
    var body: some View {
        ZStack {
            // Animated Gradient Background
            LinearGradient(
                colors: [
                    onboardingPages[currentPage].gradient[0].opacity(0.1),
                    onboardingPages[currentPage].gradient[1].opacity(0.05),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.8), value: currentPage)
            
            VStack(spacing: 0) {
                // Header with Skip Button
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ChronaSense")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                        
                        Text("Step \(currentPage + 1) of \(onboardingPages.count)")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.6)) {
                            router.completeOnboarding(selectedMode: .diabetes)
                        }
                    }) {
                        Text("Skip")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.red.opacity(0.7))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 20)
                
                Spacer()
                
                // Page Content
                VStack(spacing: 0) {
                    // Illustration/Icon Container
                    ZStack {
                        Circle()
                            .fill(onboardingPages[currentPage].illustrationBg)
                            .frame(width: 200, height: 200)
                        
                        Text(onboardingPages[currentPage].icon)
                            .font(.system(size: 100))
                            .scaleEffect(pageScale)
                    }
                    .frame(height: 280)
                    .padding(.bottom, 30)
                    
                    // Title and Description
                    VStack(spacing: 16) {
                        HStack(spacing: 4) {
                            Text(onboardingPages[currentPage].title)
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                            
                            Text(onboardingPages[currentPage].subtitle)
                                .font(.system(size: 36, weight: .semibold, design: .rounded))
                                .foregroundColor(onboardingPages[currentPage].gradient[0])
                        }
                        
                        Text(onboardingPages[currentPage].description)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(Color(red: 0.5, green: 0.55, blue: 0.65))
                            .lineSpacing(2)
                            .lineLimit(4)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .opacity(pageOpacity)
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Page Indicators
                HStack(spacing: 8) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ? onboardingPages[currentPage].gradient[0] : Color.gray.opacity(0.2))
                            .frame(width: index == currentPage ? 32 : 8, height: 6)
                            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: currentPage)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 20)
                
                // Action Buttons
                VStack(spacing: 12) {
                    if currentPage < onboardingPages.count - 1 {
                        // Next Button
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                pageOpacity = 0
                                pageScale = 0.95
                                currentPage += 1
                            }
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.easeInOut(duration: 0.4)) {
                                    pageOpacity = 1
                                    pageScale = 1.0
                                }
                            }
                        }) {
                            HStack(spacing: 10) {
                                Text("Next")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: onboardingPages[currentPage].gradient,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(
                                color: onboardingPages[currentPage].gradient[0].opacity(0.3),
                                radius: 12,
                                x: 0,
                                y: 6
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())
                    } else {
                        // Get Started Button
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.6)) {
                                router.completeOnboarding(selectedMode: .diabetes)
                            }
                        }) {
                            HStack(spacing: 10) {
                                Text("Get Started")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 16))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.3, green: 0.8, blue: 0.4),
                                        Color(red: 0.2, green: 0.7, blue: 0.3)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(
                                color: Color(red: 0.3, green: 0.8, blue: 0.4).opacity(0.3),
                                radius: 12,
                                x: 0,
                                y: 6
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())
                        
                        // Back Button on Last Page
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                pageOpacity = 0
                                pageScale = 0.95
                                currentPage -= 1
                            }
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.easeInOut(duration: 0.4)) {
                                    pageOpacity = 1
                                    pageScale = 1.0
                                }
                            }
                        }) {
                            Text("Back")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(Color.gray.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.gray.opacity(0.05))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                                )
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6)) {
                pageOpacity = 1
                pageScale = 1.0
            }
        }
    }
}

// MARK: - Page Model
struct OnboardingPageModel {
    let icon: String
    let title: String
    let subtitle: String
    let description: String
    let gradient: [Color]
    let illustrationBg: Color
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(router: AppRouter())
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
