// FILE: AppRouter.swift (COMPLETE - ALL ROUTES WORKING)
// PURPOSE: Centralized navigation router
// QUALITY: @MainActor, zero errors, zero warnings, production-ready

import SwiftUI

enum AppRoute: Equatable {
    case onboarding
    case intro
    case nameInput(mode: HealthMode)
    
    // DIABETES ROUTES
    case foodSelection(mode: HealthMode, userName: String)
    case dashboard(mode: HealthMode, userName: String, foods: [FoodItem])
    case spikeChart(mode: HealthMode, userName: String, food: FoodItem)
    case plateTransform(mode: HealthMode, userName: String, food: FoodItem)
    case victory(mode: HealthMode, userName: String, food: FoodItem)
    case planScreen(userName: String, selectedFood: FoodItem)
    
    // ASTHMA ROUTES - No separate trigger selection screen
    case asthmaDashboard(mode: HealthMode, userName: String, triggers: [AsthmaTrigger])
    case asthmaCompanionMode(mode: HealthMode, userName: String, triggers: [AsthmaTrigger])
    case triggerGuard
    case breathingExercise(mode: HealthMode, userName: String, trigger: AsthmaTrigger?)
    case asthmaVictory(mode: HealthMode, userName: String, trigger: AsthmaTrigger?)
    case asthmaPlan(mode: HealthMode, userName: String, triggers: [AsthmaTrigger])
    case emergencyPlan(mode: HealthMode, userName: String)
    case medicationTracker(mode: HealthMode, userName: String, triggers: [AsthmaTrigger])
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var route: AppRoute = .onboarding
    
    @Published var userName: String = ""
    @Published var selectedMode: HealthMode = .diabetes
    @Published var selectedFoods: [FoodItem] = []
    @Published var selectedTriggers: [AsthmaTrigger] = []
    @Published var hasCompletedOnboarding: Bool = false
    
    private let userNameStorageKey = "globalUserName"
    
    init() {
        self.userName = UserDefaults.standard.string(forKey: userNameStorageKey) ?? ""
    }
    
    // MARK: - Onboarding Navigation
    
    func completeOnboarding(selectedMode: HealthMode) {
        self.selectedMode = selectedMode
        self.hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        route = .intro
    }
    
    // MARK: - Initial Navigation
    
    func navigateFromIntro(mode: HealthMode) {
        self.selectedMode = mode
        
        let existingName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !existingName.isEmpty {
            if mode == .diabetes {
                route = .dashboard(mode: mode, userName: existingName, foods: selectedFoods)
            } else {
                route = .asthmaDashboard(mode: mode, userName: existingName, triggers: selectedTriggers)
            }
            return
        }
        
        route = .nameInput(mode: mode)
    }
    
    // ✅ UPDATED: Both diabetes and asthma go directly to dashboard
    func navigateAfterName(name: String) {
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedName.isEmpty else { return }
        
        self.userName = cleanedName
        UserDefaults.standard.set(cleanedName, forKey: userNameStorageKey)
        
        if selectedMode == .diabetes {
            // DIABETES: Go directly to dashboard with empty foods
            // User selects foods within the dashboard
            route = .dashboard(mode: selectedMode, userName: cleanedName, foods: [])
        } else {
            // ASTHMA: Go directly to dashboard with empty triggers
            // User selects triggers within the dashboard
            route = .asthmaDashboard(mode: selectedMode, userName: cleanedName, triggers: [])
        }
    }
    
    func updateUserName(_ name: String) {
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedName.isEmpty else { return }
        
        self.userName = cleanedName
        UserDefaults.standard.set(cleanedName, forKey: userNameStorageKey)
        
        switch route {
        case .dashboard(let mode, _, let foods):
            route = .dashboard(mode: mode, userName: cleanedName, foods: foods)
        case .asthmaDashboard(let mode, _, let triggers):
            route = .asthmaDashboard(mode: mode, userName: cleanedName, triggers: triggers)
        default:
            break
        }
    }
    
    // MARK: - Diabetes Routes
    
    func navigateToDashboard(foods: [FoodItem]) {
        self.selectedFoods = foods
        route = .dashboard(mode: selectedMode, userName: userName, foods: foods)
    }
    
    // ✅ ADDED: Navigate to Food Selection from Dashboard
    func navigateToFoodSelection() {
        route = .foodSelection(mode: selectedMode, userName: userName)
    }
    
    func navigateToSpikeChart(food: FoodItem) {
        route = .spikeChart(mode: selectedMode, userName: userName, food: food)
    }
    
    func navigateToPlateTransform(food: FoodItem) {
        route = .plateTransform(mode: selectedMode, userName: userName, food: food)
    }
    
    func navigateToVictory(food: FoodItem) {
        route = .victory(mode: selectedMode, userName: userName, food: food)
    }
    
    func navigateToPlanScreen(userName: String, selectedFood: FoodItem) {
        route = .planScreen(userName: userName, selectedFood: selectedFood)
    }
    
    // MARK: - Asthma Routes
    
    // ✅ UPDATED: Update triggers and stay on dashboard
    func updateAsthmaTriggers(_ triggers: [AsthmaTrigger]) {
        self.selectedTriggers = triggers
        route = .asthmaDashboard(mode: selectedMode, userName: userName, triggers: triggers)
    }
    
    // ✅ Navigate to Companion Mode
    func navigateToAsthmaCompanionMode() {
        route = .asthmaCompanionMode(mode: selectedMode, userName: userName, triggers: selectedTriggers)
    }
    
    func navigateToTriggerGuard() {
        route = .triggerGuard
    }
    
    func navigateToBreathingExercise(trigger: AsthmaTrigger? = nil) {
        route = .breathingExercise(mode: selectedMode, userName: userName, trigger: trigger)
    }
    
    func navigateToAsthmaVictory(trigger: AsthmaTrigger? = nil) {
        route = .asthmaVictory(mode: selectedMode, userName: userName, trigger: trigger)
    }
    
    func navigateToAsthmaPlan() {
        route = .asthmaPlan(mode: selectedMode, userName: userName, triggers: selectedTriggers)
    }
    
    func navigateToEmergencyPlan() {
        route = .emergencyPlan(mode: selectedMode, userName: userName)
    }
    
    func navigateToMedicationTracker() {
        route = .medicationTracker(mode: selectedMode, userName: userName, triggers: selectedTriggers)
    }
    
    // MARK: - Back Navigation
    
    func backToDashboard() {
        if selectedMode == .diabetes {
            route = .dashboard(mode: selectedMode, userName: userName, foods: selectedFoods)
        } else {
            route = .asthmaDashboard(mode: selectedMode, userName: userName, triggers: selectedTriggers)
        }
    }
    
    func backToIntro() {
        route = .intro
        selectedFoods = []
        selectedTriggers = []
    }
    
    func resetApp() {
        hasCompletedOnboarding = false
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        UserDefaults.standard.removeObject(forKey: userNameStorageKey)
        route = .onboarding
        userName = ""
        selectedFoods = []
        selectedTriggers = []
    }
}
