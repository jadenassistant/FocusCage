import SwiftUI
import SwiftData
import Foundation

@Model
class FocusSession {
    var id = UUID()
    var duration: TimeInterval // Duration in seconds
    var startTime: Date
    var endTime: Date?
    var isCompleted: Bool = false
    var sessionType: SessionType = .focus
    var mood: String? // Pre/post session mood
    var distractions: Int = 0
    var tags: [String] = []
    
    init(duration: TimeInterval, sessionType: SessionType = .focus) {
        self.duration = duration
        self.startTime = Date()
        self.sessionType = sessionType
    }
    
    var actualDuration: TimeInterval {
        guard let endTime = endTime else { return 0 }
        return endTime.timeIntervalSince(startTime)
    }
    
    var completionRate: Double {
        guard duration > 0 else { return 0 }
        return min(actualDuration / duration, 1.0)
    }
}

enum SessionType: String, CaseIterable, Codable {
    case focus = "focus"
    case shortBreak = "short_break"
    case longBreak = "long_break"
    
    var displayName: String {
        switch self {
        case .focus: return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }
    
    var defaultDuration: TimeInterval {
        switch self {
        case .focus: return 25 * 60 // 25 minutes
        case .shortBreak: return 5 * 60 // 5 minutes
        case .longBreak: return 15 * 60 // 15 minutes
        }
    }
    
    var color: Color {
        switch self {
        case .focus: return .blue
        case .shortBreak: return .green
        case .longBreak: return .orange
        }
    }
}