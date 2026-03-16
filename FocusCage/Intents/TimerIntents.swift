import Foundation
import AppIntents

struct PauseTimerIntent: AppIntent {
    static var title: LocalizedStringResource = "Pause Timer"
    static var description = IntentDescription("Pause or resume the current focus session")
    
    func perform() async throws -> some IntentResult {
        // This would connect to the TimerManager to pause/resume
        // For now, it's a placeholder
        return .result()
    }
}

struct StopTimerIntent: AppIntent {
    static var title: LocalizedStringResource = "Stop Timer"
    static var description = IntentDescription("Stop the current focus session")
    
    func perform() async throws -> some IntentResult {
        // This would connect to the TimerManager to stop the timer
        // For now, it's a placeholder
        return .result()
    }
}

struct StartFocusSessionIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Focus Session"
    static var description = IntentDescription("Start a new focus session")
    
    @Parameter(title: "Duration (minutes)")
    var duration: Int
    
    func perform() async throws -> some IntentResult {
        // This would connect to the TimerManager to start a session
        // For now, it's a placeholder
        return .result()
    }
}