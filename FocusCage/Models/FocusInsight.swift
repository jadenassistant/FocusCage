import SwiftUI
import SwiftData
import Foundation

@Model
class FocusInsight {
    var id = UUID()
    var generatedAt: Date
    var insightType: InsightType
    var title: String
    var message: String
    var confidence: Double // 0.0 to 1.0
    var dataPoints: Int // Number of sessions used to generate this insight
    var isRead: Bool = false
    
    init(type: InsightType, title: String, message: String, confidence: Double, dataPoints: Int) {
        self.generatedAt = Date()
        self.insightType = type
        self.title = title
        self.message = message
        self.confidence = confidence
        self.dataPoints = dataPoints
    }
}

enum InsightType: String, CaseIterable, Codable {
    case productivity = "productivity"
    case patterns = "patterns"
    case recommendations = "recommendations"
    case achievements = "achievements"
    
    var displayName: String {
        switch self {
        case .productivity: return "Productivity"
        case .patterns: return "Focus Patterns"
        case .recommendations: return "Recommendations"
        case .achievements: return "Achievements"
        }
    }
    
    var icon: String {
        switch self {
        case .productivity: return "chart.line.uptrend.xyaxis"
        case .patterns: return "waveform.path.ecg"
        case .recommendations: return "lightbulb.fill"
        case .achievements: return "trophy.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .productivity: return .blue
        case .patterns: return .purple
        case .recommendations: return .orange
        case .achievements: return .yellow
        }
    }
}