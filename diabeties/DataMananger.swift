//
//  DataManager.swift
//  ChronaSense2
//
//  Created by Ashfaq ahmed on 29/01/26.
//

// FILE: DataManager.swift
// PURPOSE: Helper class to save and load REAL user data
// NO FAKE DATA - Everything is saved to UserDefaults

import Foundation

@MainActor
class AsthmaDataManager {
    static let shared = AsthmaDataManager()
    
    private init() {}
    
    // MARK: - Save Data
    
    func logTrigger(userName: String, trigger: AsthmaTrigger, notes: String? = nil) {
        var logs = loadTriggerLogs(userName: userName)
        
        let newLog = TriggerLog(
            triggerName: trigger.name,
            triggerEmoji: trigger.emoji,
            severity: trigger.severity.rawValue,
            notes: notes
        )
        
        logs.append(newLog)
        saveTriggerLogs(userName: userName, logs: logs)
    }
    
    func logBreathingExercise(userName: String, cycles: Int, triggerName: String? = nil) {
        var logs = loadBreathingLogs(userName: userName)
        
        let newLog = BreathingLog(cyclesCompleted: cycles, triggerName: triggerName)
        
        logs.append(newLog)
        saveBreathingLogs(userName: userName, logs: logs)
    }
    
    func logPeakFlow(userName: String, value: Int) {
        var logs = loadPeakFlowLogs(userName: userName)
        
        let newLog = PeakFlowLog(value: value)
        
        logs.append(newLog)
        savePeakFlowLogs(userName: userName, logs: logs)
    }
    
    // MARK: - Load Data
    
    func loadTriggerLogs(userName: String) -> [TriggerLog] {
        if let data = UserDefaults.standard.data(forKey: "triggerLogs_\(userName)"),
           let logs = try? JSONDecoder().decode([TriggerLog].self, from: data) {
            return logs
        }
        return []
    }
    
    func loadBreathingLogs(userName: String) -> [BreathingLog] {
        if let data = UserDefaults.standard.data(forKey: "breathingLogs_\(userName)"),
           let logs = try? JSONDecoder().decode([BreathingLog].self, from: data) {
            return logs
        }
        return []
    }
    
    func loadPeakFlowLogs(userName: String) -> [PeakFlowLog] {
        if let data = UserDefaults.standard.data(forKey: "peakFlowLogs_\(userName)"),
           let logs = try? JSONDecoder().decode([PeakFlowLog].self, from: data) {
            return logs
        }
        return []
    }
    
    // MARK: - Private Save Methods
    
    private func saveTriggerLogs(userName: String, logs: [TriggerLog]) {
        if let data = try? JSONEncoder().encode(logs) {
            UserDefaults.standard.set(data, forKey: "triggerLogs_\(userName)")
        }
    }
    
    private func saveBreathingLogs(userName: String, logs: [BreathingLog]) {
        if let data = try? JSONEncoder().encode(logs) {
            UserDefaults.standard.set(data, forKey: "breathingLogs_\(userName)")
        }
    }
    
    private func savePeakFlowLogs(userName: String, logs: [PeakFlowLog]) {
        if let data = try? JSONEncoder().encode(logs) {
            UserDefaults.standard.set(data, forKey: "peakFlowLogs_\(userName)")
        }
    }
    
    // MARK: - Streak Management
    
    func getCurrentStreak(userName: String) -> Int {
        UserDefaults.standard.integer(forKey: "currentStreak_\(userName)")
    }
    
    func incrementStreak(userName: String) {
        let current = getCurrentStreak(userName: userName)
        UserDefaults.standard.set(current + 1, forKey: "currentStreak_\(userName)")
    }
    
    func resetStreak(userName: String) {
        UserDefaults.standard.set(0, forKey: "currentStreak_\(userName)")
    }
    
    // MARK: - Stats
    
    func getTotalBreathingExercises(userName: String) -> Int {
        return loadBreathingLogs(userName: userName).count
    }
    
    func getTotalBreathingCycles(userName: String) -> Int {
        let logs = loadBreathingLogs(userName: userName)
        return logs.reduce(0) { sum, log in
            sum + log.cyclesCompleted
        }
    }
    
    func getTodayBreathingExercises(userName: String) -> Int {
        let logs = loadBreathingLogs(userName: userName)
        let today = Date()
        return logs.filter { Calendar.current.isDate($0.date, inSameDayAs: today) }.count
    }
    
    func getMostFrequentTrigger(userName: String) -> String? {
        let logs = loadTriggerLogs(userName: userName)
        var counts: [String: Int] = [:]
        for log in logs {
            counts[log.triggerName, default: 0] += 1
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }
    
    func getAveragePeakFlow(userName: String, days: Int = 7) -> Int? {
        let logs = loadPeakFlowLogs(userName: userName)
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let recentLogs = logs.filter { $0.date >= cutoffDate }
        
        guard !recentLogs.isEmpty else { return nil }
        
        let sum = recentLogs.reduce(0) { sum, log in
            sum + log.value
        }
        return sum / recentLogs.count
    }
}
