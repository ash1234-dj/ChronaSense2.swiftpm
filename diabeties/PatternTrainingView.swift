import SwiftUI

struct PatternTrainingView: View {
    let selectedMode: HealthMode
    let userName: String
    @ObservedObject var router: AppRouter

    var body: some View {
        VStack(spacing: 20) {
            Text("Pattern Training")
                .font(.largeTitle)
                .bold()
            Text("User: \(userName)")
            Text("Mode: \(String(describing: selectedMode))")

            Button("Back to Dashboard") {
                withAnimation { router.backToDashboard() }
            }
        }
        .padding()
    }
}

#Preview {
    PatternTrainingView(selectedMode: .diabetes, userName: "Alex", router: AppRouter())
}
