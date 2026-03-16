import SwiftUI
import ActivityKit

struct FocusTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var sessionType: String
        var timeRemaining: TimeInterval
        var isRunning: Bool
        var isPaused: Bool
        
        var formattedTime: String {
            let minutes = Int(timeRemaining) / 60
            let seconds = Int(timeRemaining) % 60
            return String(format: "%02d:%02d", minutes, seconds)
        }
        
        var statusText: String {
            if !isRunning {
                return "Complete"
            } else if isPaused {
                return "Paused"
            } else {
                return "Focusing"
            }
        }
    }
}

// MARK: - Live Activity Views

struct FocusTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusTimerAttributes.self) { context in
            // Lock Screen view
            LockScreenLiveActivityView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded view
                DynamicIslandExpandedRegion(.leading) {
                    HStack {
                        Image(systemName: context.state.isRunning ? "brain.head.profile" : "checkmark.circle.fill")
                            .foregroundColor(context.state.isRunning ? .blue : .green)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(context.state.sessionType)
                                .font(.caption)
                                .fontWeight(.semibold)
                            Text(context.state.statusText)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    VStack {
                        Text(context.state.formattedTime)
                            .font(.title2)
                            .fontWeight(.bold)
                            .monospacedDigit()
                        
                        if context.state.isRunning && !context.state.isPaused {
                            ProgressView(value: progressValue(for: context))
                                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                                .scaleEffect(x: 1, y: 0.5)
                        }
                    }
                }
                
                DynamicIslandExpandedRegion(.center) {
                    // Empty center region
                    Color.clear
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 20) {
                        Button(intent: PauseTimerIntent()) {
                            Image(systemName: context.state.isPaused ? "play.fill" : "pause.fill")
                                .font(.title3)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!context.state.isRunning)
                        
                        Button(intent: StopTimerIntent()) {
                            Image(systemName: "stop.fill")
                                .font(.title3)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            } compactLeading: {
                // Compact leading view
                Image(systemName: context.state.isRunning ? "brain.head.profile" : "checkmark.circle.fill")
                    .foregroundColor(context.state.isRunning ? .blue : .green)
            } compactTrailing: {
                // Compact trailing view
                Text(context.state.formattedTime)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            } minimal: {
                // Minimal view
                Image(systemName: context.state.isRunning ? "timer" : "checkmark.circle.fill")
                    .foregroundColor(context.state.isRunning ? .blue : .green)
            }
        }
    }
    
    private func progressValue(for context: ActivityViewContext<FocusTimerAttributes>) -> Double {
        // This would need to be calculated based on session duration
        // For now, return a placeholder
        return 0.5
    }
}

struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<FocusTimerAttributes>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: context.state.isRunning ? "brain.head.profile" : "checkmark.circle.fill")
                    .foregroundColor(context.state.isRunning ? .blue : .green)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("FocusCage")
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text(context.state.sessionType)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(context.state.formattedTime)
                        .font(.title2)
                        .fontWeight(.bold)
                        .monospacedDigit()
                    Text(context.state.statusText)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            if context.state.isRunning && !context.state.isPaused {
                ProgressView(value: 0.5) // Placeholder progress
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .scaleEffect(x: 1, y: 0.8)
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}