import SwiftUI

struct AsthmaVictoryScreen: View {
    let selectedMode: HealthMode
    let userName: String
    let trigger: AsthmaTrigger?
    @ObservedObject var router: AppRouter
    
    @State private var showConfetti = false
    @State private var badgeScale: [CGFloat] = [0, 0, 0]
    @State private var pulsing = false
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.90, green: 0.96, blue: 0.98),
                    Color(red: 0.92, green: 0.97, blue: 0.94),
                    Color(red: 0.95, green: 0.93, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if showConfetti {
                AsthmaConfettiView()
                    .ignoresSafeArea()
            }
            
            ScrollView {
                VStack(spacing: 28) {
                    Spacer().frame(height: 20)
                    
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            Text("✨")
                                .font(.system(size: 44))
                                .scaleEffect(pulsing ? 1.08 : 1.0)

                            Text("🫁")
                                .font(.system(size: 56))
                                .scaleEffect(pulsing ? 1.1 : 1.0)

                            Text("✨")
                                .font(.system(size: 44))
                                .scaleEffect(pulsing ? 1.08 : 1.0)
                        }
                        
                        Text("\(userName), YOU DID IT!")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.22, green: 0.45, blue: 0.72),
                                        Color(red: 0.27, green: 0.60, blue: 0.73)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .minimumScaleFactor(0.7)
                            .multilineTextAlignment(.center)
                        
                        Text("Take a calm breath. Your lungs just completed a great session.")
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.43, blue: 0.53))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                        
                        if let trigger = trigger {
                            Text("You handled \(trigger.name) with confidence.")
                                .font(.system(size: 22, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.35, green: 0.46, blue: 0.56))
                                .multilineTextAlignment(.center)
                        }
                    }
                    .opacity(showContent ? 1 : 0)
                    
                    VStack(spacing: 24) {
                        AsthmaAchievementBadge(
                            emoji: "✅",
                            title: "Exercise Complete",
                            subtitle: "5 breathing cycles",
                            badgeColor: .green
                        )
                        .scaleEffect(badgeScale[0])
                        
                        AsthmaAchievementBadge(
                            emoji: "🫁",
                            title: "Airways Relaxed",
                            subtitle: "Breathing improved",
                            badgeColor: .blue
                        )
                        .scaleEffect(badgeScale[1])
                        
                        AsthmaAchievementBadge(
                            emoji: "💪",
                            title: "Control Mastered",
                            subtitle: "Asthma handled well",
                            badgeColor: .purple
                        )
                        .scaleEffect(badgeScale[2])
                    }
                    
                    Button(action: {
                        router.backToDashboard()
                    }) {
                        Text("Back to Dashboard")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity, minHeight: 64)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.24, green: 0.60, blue: 0.76),
                                                Color(red: 0.20, green: 0.72, blue: 0.66)
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                            .foregroundColor(.white)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.top, 4)
                }
                .padding()
            }
        }
        .onAppear {
            startCelebration()
        }
    }
    
    func startCelebration() {
        showConfetti = true
        showContent = true
        
        badgeScale = [1, 1, 1]
        
        withAnimation(.easeInOut(duration: 1.6).repeatForever()) {
            pulsing = true
        }
    }
}

// MARK: - Achievement Badge
struct AsthmaAchievementBadge: View {
    let emoji: String
    let title: String
    let subtitle: String
    let badgeColor: Color
    
    var body: some View {
        HStack(spacing: 20) {
            Text(emoji)
                .font(.system(size: 50))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.5))
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(badgeColor.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(badgeColor.opacity(0.20), lineWidth: 1)
                )
        )
    }
}

// MARK: - Confetti View
struct AsthmaConfettiView: View {
    @State private var pieces: [AsthmaConfettiPiece] = []
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { piece in
                    Text(piece.emoji)
                        .position(x: piece.x, y: piece.y)
                        .opacity(piece.opacity)
                }
            }
            .onAppear {
                generatePieces(width: geo.size.width)
                animatePieces(height: geo.size.height)
            }
        }
    }
    
    func generatePieces(width: CGFloat) {
        pieces = (0..<22).map { index in
            AsthmaConfettiPiece(
                id: index,
                emoji: ["✨", "⭐", "💫"].randomElement() ?? "✨",
                x: CGFloat.random(in: 0...width),
                y: -20,
                opacity: 1
            )
        }
    }
    
    func animatePieces(height: CGFloat) {
        for i in pieces.indices {
            withAnimation(.linear(duration: 4)) {
                pieces[i].y = height + 50
                pieces[i].opacity = 0
            }
        }
    }
}

// MARK: - Confetti Piece Model
struct AsthmaConfettiPiece: Identifiable {
    let id: Int
    let emoji: String
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
}

#Preview {
    AsthmaVictoryScreen(
        selectedMode: .asthma,
        userName: "Arjun",
        trigger: AsthmaTrigger(
            name: "Cold Air",
            emoji: "❄️",
            severity: .moderate,
            category: .environmental,
            education: "Cold air can trigger airways"
        ),
        router: AppRouter()
    )
}
