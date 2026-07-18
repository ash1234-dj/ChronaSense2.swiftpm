// FILE: ContentView.swift (COMPLETE FIX - ZERO WARNINGS)
// PURPOSE: Root content view with DIABETES + ASTHMA routing
// QUALITY: Production-ready, zero errors, zero warnings, WWDC-ready

import SwiftUI

struct ContentView: View {
    @StateObject private var router = AppRouter()
    @AppStorage("medicationAdherence") private var medicationAdherence: Int = 100

    var body: some View {
        ZStack {
            switch router.route {
            // ROUTE 1: Onboarding
            case .onboarding:
                OnboardingView(router: router)
                    .transition(.opacity)
                    
            // ROUTE 2: Intro (Mode Selection)
            case .intro:
                IntroView(router: router)
                    .transition(.opacity)

            // ROUTE 3: Name Input
            case .nameInput(let mode):
                NameInputView(selectedMode: mode, router: router)
                    .transition(.move(edge: .trailing))

            // ====== DIABETES ROUTES ======
            
            // ROUTE 4: Food Selection (Diabetes)
            case .foodSelection(let mode, let userName):
                FoodSelectionView(selectedMode: mode, userName: userName, router: router)
                    .transition(.move(edge: .trailing))

            // ROUTE 5: Dashboard (Diabetes)
            case .dashboard(let mode, let userName, let foods):
                DashboardView(selectedMode: mode, userName: userName, selectedFoods: foods, router: router)
                    .transition(.move(edge: .trailing))

            // ROUTE 6: Spike Chart (Diabetes)
            case .spikeChart(let mode, let userName, let food):
                SpikeChartView(selectedMode: mode, userName: userName, selectedFood: food, router: router)
                    .transition(.move(edge: .trailing))

            // ROUTE 7: Plate Transform (Diabetes)
            case .plateTransform(let mode, let userName, let food):
                PlateTransformView(selectedMode: mode, userName: userName, selectedFood: food, router: router)
                    .transition(.move(edge: .trailing))

            // ROUTE 8: Victory Screen (Diabetes)
            case .victory(let mode, let userName, let food):
                VictoryScreen(selectedMode: mode, userName: userName, selectedFood: food, router: router)
                    .transition(.move(edge: .trailing))

            // ROUTE 9: Plan Screen (Diabetes)
            case .planScreen(let userName, let selectedFood):
                PlanScreen(userName: userName, selectedFood: selectedFood, router: router)
                    .transition(.move(edge: .trailing))
            
            // ====== ASTHMA ROUTES ======
            
            // ROUTE 10: Asthma Companion Mode
            case .asthmaCompanionMode(_, let userName, let triggers):
                AsthmaCompanionModeView(
                    userName: userName,
                    triggers: triggers,
                    medicationAdherence: medicationAdherence,
                    isPresented: Binding(
                        get: { true },
                        set: { isPresented in
                            if !isPresented {
                                router.backToDashboard()
                            }
                        }
                    )
                )
                .transition(.move(edge: .trailing))

            // ROUTE 11: Asthma Dashboard
            case .asthmaDashboard(let mode, let userName, let triggers):
                AsthmaDashboardView(selectedMode: mode, userName: userName, selectedTriggers: triggers, router: router)
                    .transition(.move(edge: .trailing))
            
            // ROUTE 12: Trigger Guard
            case .triggerGuard:
                AsthmaTriggerGuardView(router: router)
                    .transition(.move(edge: .trailing))
            
            // ROUTE 13: Breathing Exercise
            case .breathingExercise(let mode, let userName, let trigger):
                BreathingExerciseView(selectedMode: mode, userName: userName, trigger: trigger, router: router)
                    .transition(.move(edge: .trailing))
            
            // ROUTE 14: Asthma Victory
            case .asthmaVictory(let mode, let userName, let trigger):
                AsthmaVictoryScreen(selectedMode: mode, userName: userName, trigger: trigger, router: router)
                    .transition(.move(edge: .trailing))
            
            // ROUTE 15: Asthma Plan
            case .asthmaPlan(let mode, let userName, let triggers):
                AsthmaPlanScreen(selectedMode: mode, userName: userName, selectedTriggers: triggers, router: router)
                    .transition(.move(edge: .trailing))

            // ROUTE 16: Emergency Plan (Asthma)
            case .emergencyPlan(let mode, let userName):
                EmergencyActionPlanView(userName: userName, selectedMode: mode, router: router)
                    .transition(.move(edge: .trailing))

            // ROUTE 17: Medication Tracker
            case .medicationTracker(let mode, let userName, let triggers):
                MedicationTrackerView(selectedMode: mode, userName: userName, selectedTriggers: triggers, router: router)
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: router.route)
        .onAppear {
            let hasCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
            if hasCompleted {
                router.route = .intro
            } else {
                router.route = .onboarding
            }
        }
    }
}

#Preview {
    ContentView()
}
