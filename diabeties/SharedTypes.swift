//
//  SharedTypes.swift
//  ChronaSense2
//
//  Created by Ashfaq ahmed on 24/01/26.
//

// FILE: SharedTypes.swift
// PURPOSE: SINGLE SOURCE OF TRUTH - All shared type definitions
// NO DUPLICATES - All models defined here once

import SwiftUI

// MARK: - Health Mode Enum
enum HealthMode: String, Equatable, Codable, CaseIterable {
    case diabetes = "DIABETES"
    case asthma = "ASTHMA"
    
    var emoji: String {
        switch self {
        case .diabetes: return "🍭"
        case .asthma: return "🌬️"
        }
    }
    
    var subtitle: String {
        switch self {
        case .diabetes: return "Track glucose & meals"
        case .asthma: return "Monitor breathing & triggers"
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .diabetes: return Color(red: 0.9, green: 0.7, blue: 0.95)
        case .asthma: return Color(red: 0.7, green: 0.85, blue: 0.95)
        }
    }
    
    var secondaryColor: Color {
        switch self {
        case .diabetes: return Color(red: 0.95, green: 0.85, blue: 0.98)
        case .asthma: return Color(red: 0.85, green: 0.93, blue: 0.98)
        }
    }
}

// MARK: - Food Item Model (Diabetes)
struct FoodItem: Identifiable, Equatable, Codable, Hashable {
    var id: UUID
    let name: String
    let emoji: String
    let carbs: Int
    let category: FoodCategory
    
    enum FoodCategory: String, Codable, Hashable {
        case indian, international, snacks, drinks
    }
    
    init(name: String, emoji: String, carbs: Int, category: FoodCategory) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.carbs = carbs
        self.category = category
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, emoji, carbs, category
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.emoji = try container.decode(String.self, forKey: .emoji)
        self.carbs = try container.decode(Int.self, forKey: .carbs)
        self.category = try container.decode(FoodCategory.self, forKey: .category)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(emoji, forKey: .emoji)
        try container.encode(carbs, forKey: .carbs)
        try container.encode(category, forKey: .category)
    }
    
    static func == (lhs: FoodItem, rhs: FoodItem) -> Bool {
        return lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// ==========================================
// MARK: - ASTHMA MODELS (Complete & Unified)
// ==========================================

// MARK: - Asthma Severity Enum
enum AsthmaSeverity: String, Codable, CaseIterable, Equatable {
    case mild = "MILD"
    case moderate = "MODERATE"
    case severe = "SEVERE"
    
    var color: Color {
        switch self {
        case .mild: return .green
        case .moderate: return .orange
        case .severe: return .red
        }
    }
}

// MARK: - Asthma Trigger Model (Master Definition)
struct AsthmaTrigger: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let name: String
    let emoji: String
    let severity: AsthmaSeverity
    let category: TriggerCategory
    let education: String
    
    enum TriggerCategory: String, Codable, Hashable {
        case environmental, activity, allergen, weather
    }
    
    init(
        name: String,
        emoji: String,
        severity: AsthmaSeverity,
        category: TriggerCategory,
        education: String
    ) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.severity = severity
        self.category = category
        self.education = education
    }
    
    static func == (lhs: AsthmaTrigger, rhs: AsthmaTrigger) -> Bool {
        return lhs.id == rhs.id && lhs.name == rhs.name
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(name)
    }
}

// MARK: - Trigger Log Model
struct TriggerLog: Identifiable, Codable {
    let id: UUID
    let triggerName: String
    let triggerEmoji: String
    let severity: String
    let notes: String?
    let date: Date
    
    init(triggerName: String, triggerEmoji: String, severity: String, notes: String? = nil) {
        self.id = UUID()
        self.triggerName = triggerName
        self.triggerEmoji = triggerEmoji
        self.severity = severity
        self.notes = notes
        self.date = Date()
    }
}

// MARK: - Breathing Log Model
struct BreathingLog: Identifiable, Codable {
    let id: UUID
    let cyclesCompleted: Int
    let triggerName: String?
    let date: Date
    
    init(cyclesCompleted: Int, triggerName: String? = nil) {
        self.id = UUID()
        self.cyclesCompleted = cyclesCompleted
        self.triggerName = triggerName
        self.date = Date()
    }
}

// MARK: - Peak Flow Log Model
struct PeakFlowLog: Identifiable, Codable {
    let id: UUID
    let value: Int
    let date: Date
    
    init(value: Int) {
        self.id = UUID()
        self.value = value
        self.date = Date()
    }
}

// MARK: - Asthma Risk Zone Enum
enum AsthmaRiskZone: Equatable {
    case green, yellow, red
    
    var color: Color {
        switch self {
        case .green: return .green
        case .yellow: return .orange
        case .red: return .red
        }
    }
    
    var label: String {
        switch self {
        case .green: return "SAFE"
        case .yellow: return "CAUTION"
        case .red: return "HIGH RISK"
        }
    }
}

// MARK: - Asthma Weather Data Model
struct AsthmaWeatherData {
    let zone: AsthmaRiskZone
    let risk: Double
    let message: String
    let triggers: [String]
}


// MARK: - Companion Mode Shared Models
enum CompanionStep: Int, CaseIterable {
    case riskAnalysis
    case safetyPlan
    case medicationReminder
    case guardianMode
    case emergencySupport
    case emotionalSupport
    case learning
}

enum AsthmaRiskLevel: String, Codable, Equatable, CaseIterable {
    case low
    case moderate
    case high

    var emoji: String {
        switch self {
        case .low: return "✅"
        case .moderate: return "⚠️"
        case .high: return "🆘"
        }
    }

    var label: String {
        switch self {
        case .low: return "LOW"
        case .moderate: return "MODERATE"
        case .high: return "HIGH"
        }
    }

    var message: String {
        switch self {
        case .low: return "Low risk today. Keep following your plan."
        case .moderate: return "Moderate risk today. Stay alert and avoid triggers."
        case .high: return "High risk today. Take extra precautions and keep rescue support ready."
        }
    }

    var color: Color {
        switch self {
        case .low: return .green
        case .moderate: return .orange
        case .high: return .red
        }
    }
}

typealias RiskLevel = AsthmaRiskLevel

struct SafetyAction: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let icon: String
    let title: String
    let tips: [String]

    init(icon: String, title: String, tips: [String]) {
        self.id = UUID()
        self.icon = icon
        self.title = title
        self.tips = tips
    }
}

struct DailyLog: Codable, Equatable {
    var date: Date
    var symptoms: [String]
    var triggers: [String]
    var medicationsTaken: [String]
    var notes: String

    init(
        date: Date = Date(),
        symptoms: [String] = [],
        triggers: [String] = [],
        medicationsTaken: [String] = [],
        notes: String = ""
    ) {
        self.date = date
        self.symptoms = symptoms
        self.triggers = triggers
        self.medicationsTaken = medicationsTaken
        self.notes = notes
    }
}

#Preview {
    AsthmaTriggerGuardView(router: AppRouter())
}

