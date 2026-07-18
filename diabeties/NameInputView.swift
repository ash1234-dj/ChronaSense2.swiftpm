// FILE: NameInputView.swift
// PURPOSE: STEP 2 - Name Input with SMART Navigation (Diabetes or Asthma)

import SwiftUI

// MARK: - Name Input View
struct NameInputView: View {
    let selectedMode: HealthMode
    @ObservedObject var router: AppRouter
    @State private var name: String = ""
    
    let suggestedNames = ["PRIYA", "RAHUL", "ANANYA", "ARJUN", "SNEHA", "ROHAN"]
    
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
            
            VStack(spacing: 40) {
                Spacer()
                
                VStack(spacing: 16) {
                    Text(selectedMode.emoji)
                        .font(.system(size: 80))
                    
                    Text("What's your name?")
                        .font(.system(size: 44, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                }
                .padding(.top, 40)
                
                VStack(spacing: 0) {
                    HStack {
                        Text(name.isEmpty ? "TAP TO TYPE" : name)
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundColor(name.isEmpty ? Color.gray.opacity(0.4) : Color(red: 0.3, green: 0.25, blue: 0.4))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        if !name.isEmpty {
                            Button(action: {
                                if !name.isEmpty {
                                    name.removeLast()
                                }
                            }) {
                                Image(systemName: "delete.left.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(Color(red: 0.5, green: 0.45, blue: 0.55))
                            }
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 28)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                            )
                    )
                    .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
                }
                .padding(.horizontal, 50)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(suggestedNames, id: \.self) { suggestion in
                            Button(action: { name = suggestion }) {
                                Text(suggestion)
                                    .font(.system(size: 22, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.5))
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 14)
                                    .background(
                                        Capsule()
                                            .fill(Color.white.opacity(0.7))
                                            .overlay(
                                                Capsule()
                                                    .stroke(Color.black.opacity(0.3), lineWidth: 1)
                                            )
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 50)
                }
                
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        ForEach(["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"], id: \.self) { letter in
                            KeyButton(letter: letter, action: { name.append(letter) })
                        }
                    }
                    
                    HStack(spacing: 8) {
                        Spacer().frame(width: 20)
                        ForEach(["A", "S", "D", "F", "G", "H", "J", "K", "L"], id: \.self) { letter in
                            KeyButton(letter: letter, action: { name.append(letter) })
                        }
                        Spacer().frame(width: 20)
                    }
                    
                    HStack(spacing: 8) {
                        Spacer().frame(width: 60)
                        ForEach(["Z", "X", "C", "V", "B", "N", "M"], id: \.self) { letter in
                            KeyButton(letter: letter, action: { name.append(letter) })
                        }
                        Spacer().frame(width: 60)
                    }
                    
                    HStack(spacing: 8) {
                        Button(action: { name.append(" ") }) {
                            Text("SPACE")
                                .font(.system(size: 20, weight: .medium, design: .rounded))
                                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.5))
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.8))
                                        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 50)
                
                // FIXED: Smart navigation based on mode
                Button(action: {
                    withAnimation {
                        router.navigateAfterName(name: name)
                    }
                }) {
                    HStack(spacing: 12) {
                        Text("DONE")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 80)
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
                .padding(.horizontal, 50)
                .disabled(name.isEmpty)
                .opacity(name.isEmpty ? 0.5 : 1.0)
                
                Spacer()
            }
        }
        .accessibilityLabel("Name input screen for \(selectedMode.rawValue)")
    }
}

// MARK: - Keyboard Button
struct KeyButton: View {
    let letter: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(letter)
                .font(.system(size: 24, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.4))
                .frame(width: 60, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.8))
                        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
struct NameInputView_Previews: PreviewProvider {
    static var previews: some View {
        NameInputView(selectedMode: .diabetes, router: AppRouter())
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
