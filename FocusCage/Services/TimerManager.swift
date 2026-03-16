import SwiftUI
import SwiftData
import Foundation
import Combine
import UserNotifications
import ActivityKit

@MainActor
class TimerManager: ObservableObject {
    @Published var currentSession: FocusSession?
    @Published var timeRemaining: TimeInterval = 0
    @Published var isRunning = false
    @Published var isPaused = false
    @Published var sessionType: SessionType = .focus
    @Published var customDuration: TimeInterval = 25 * 60 // 25 minutes default
    
    private var timer: Timer?
    private var modelContext: ModelContext?
    private var liveActivity: Activity<FocusTimerAttributes>?
    
    init() {
        setupNotifications()
    }
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - Timer Controls
    
    func startTimer(duration: TimeInterval? = nil, type: SessionType = .focus) {
        let sessionDuration = duration ?? type.defaultDuration
        
        // Create new session
        let session = FocusSession(duration: sessionDuration, sessionType: type)
        currentSession = session
        timeRemaining = sessionDuration
        sessionType = type
        isRunning = true
        isPaused = false
        
        // Save to SwiftData
        modelContext?.insert(session)
        try? modelContext?.save()
        
        // Start Live Activity
        startLiveActivity()
        
        // Start timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                self.tick()
            }
        }
        
        // Schedule notification
        scheduleNotification(for: sessionDuration)
    }
    
    func pauseTimer() {
        isPaused = true
        timer?.invalidate()
        timer = nil
        updateLiveActivity()
    }
    
    func resumeTimer() {
        isPaused = false
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                self.tick()
            }
        }
        updateLiveActivity()
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false
        
        // Complete session
        if let session = currentSession {
            session.endTime = Date()
            try? modelContext?.save()
        }
        
        // End Live Activity
        endLiveActivity()
        
        // Clear notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        currentSession = nil
        timeRemaining = customDuration
    }
    
    private func tick() {
        guard timeRemaining > 0 else {
            completeSession()
            return
        }
        
        timeRemaining -= 1
        updateLiveActivity()
    }
    
    private func completeSession() {
        guard let session = currentSession else { return }
        
        session.endTime = Date()
        session.isCompleted = true
        try? modelContext?.save()
        
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false
        
        // End Live Activity
        endLiveActivity()
        
        // Show completion notification
        showCompletionNotification()
        
        // Auto-start break if it was a focus session
        if sessionType == .focus {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.startTimer(type: .shortBreak)
            }
        }
    }
    
    // MARK: - Live Activities
    
    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        let attributes = FocusTimerAttributes()
        let contentState = FocusTimerAttributes.ContentState(
            sessionType: sessionType.displayName,
            timeRemaining: timeRemaining,
            isRunning: isRunning,
            isPaused: isPaused
        )
        
        let activityContent = ActivityContent(
            state: contentState,
            staleDate: Date().addingTimeInterval(timeRemaining + 10)
        )
        
        do {
            liveActivity = try Activity.request(
                attributes: attributes,
                content: activityContent,
                pushType: nil
            )
        } catch {
            print("Failed to start Live Activity: \\(error)")
        }
    }
    
    private func updateLiveActivity() {
        guard let activity = liveActivity else { return }
        
        let contentState = FocusTimerAttributes.ContentState(
            sessionType: sessionType.displayName,
            timeRemaining: timeRemaining,
            isRunning: isRunning,
            isPaused: isPaused
        )
        
        let activityContent = ActivityContent(
            state: contentState,
            staleDate: Date().addingTimeInterval(timeRemaining + 10)
        )
        
        Task {
            await activity.update(activityContent)
        }
    }
    
    private func endLiveActivity() {
        guard let activity = liveActivity else { return }
        
        let contentState = FocusTimerAttributes.ContentState(
            sessionType: "Session Complete",
            timeRemaining: 0,
            isRunning: false,
            isPaused: false
        )
        
        let activityContent = ActivityContent(
            state: contentState,
            staleDate: Date().addingTimeInterval(10)
        )
        
        Task {
            await activity.end(activityContent, dismissalPolicy: .immediate)
        }
        
        liveActivity = nil
    }
    
    // MARK: - Notifications
    
    private func setupNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
    
    private func scheduleNotification(for duration: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "FocusCage"
        content.body = sessionType == .focus ? "Focus session complete! Time for a break." : "Break time over! Ready to focus?"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: duration, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func showCompletionNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Session Complete! 🎉"
        content.body = "\\(sessionType.displayName) session finished. Great work!"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - Utilities
    
    func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var progressPercentage: Double {
        guard let session = currentSession, session.duration > 0 else { return 0 }
        return 1.0 - (timeRemaining / session.duration)
    }
}