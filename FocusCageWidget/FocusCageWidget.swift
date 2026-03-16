import SwiftUI
import WidgetKit
import AppIntents

struct FocusCageWidget: Widget {
    let kind = "FocusCageWidget"
    
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: ConfigurationAppIntent.self,
            provider: Provider()
        ) { entry in
            FocusCageWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Focus Timer")
        .description("Quick access to your focus timer")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
    let isActive: Bool
    let timeRemaining: TimeInterval
    let sessionType: String
    let todaySessionsCount: Int
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(
            date: Date(),
            configuration: ConfigurationAppIntent(),
            isActive: false,
            timeRemaining: 25 * 60,
            sessionType: "Focus",
            todaySessionsCount: 3
        )
    }
    
    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        SimpleEntry(
            date: Date(),
            configuration: configuration,
            isActive: false,
            timeRemaining: 25 * 60,
            sessionType: "Focus",
            todaySessionsCount: 3
        )
    }
    
    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        // Generate timeline entries
        let currentDate = Date()
        let entry = SimpleEntry(
            date: currentDate,
            configuration: configuration,
            isActive: false,
            timeRemaining: 25 * 60,
            sessionType: "Focus",
            todaySessionsCount: 3
        )
        
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        return timeline
    }
}

struct FocusCageWidgetEntryView: View {
    var entry: SimpleEntry
    
    var body: some View {
        if entry.configuration.widgetSize == .small {
            SmallWidgetView(entry: entry)
        } else {
            MediumWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        VStack(spacing: 8) {
            // Header
            HStack {
                Image(systemName: entry.isActive ? "brain.head.profile" : "timer")
                    .foregroundColor(entry.isActive ? .blue : .gray)
                    .font(.caption)
                
                Spacer()
                
                Text("\\(entry.todaySessionsCount)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.blue.opacity(0.2))
                    )
                    .foregroundColor(.blue)
            }
            
            // Main content
            if entry.isActive {
                VStack(spacing: 2) {
                    Text(formatTime(entry.timeRemaining))
                        .font(.title2)
                        .fontWeight(.bold)
                        .monospacedDigit()
                    
                    Text(entry.sessionType)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Progress circle
                ZStack {
                    Circle()
                        .stroke(.gray.opacity(0.2), lineWidth: 3)
                    
                    Circle()
                        .trim(from: 0, to: 0.7) // Example progress
                        .stroke(.blue, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(height: 40)
            } else {
                Spacer()
                
                Button(intent: QuickStartIntent()) {
                    VStack(spacing: 2) {
                        Image(systemName: "play.fill")
                            .font(.title3)
                        Text("Start")
                            .font(.caption)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
        }
        .padding()
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MediumWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        HStack(spacing: 16) {
            // Left side - Timer or stats
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(.blue)
                    Text("FocusCage")
                        .font(.headline)
                        .fontWeight(.semibold)
                    Spacer()
                }
                
                if entry.isActive {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(formatTime(entry.timeRemaining))
                            .font(.title)
                            .fontWeight(.bold)
                            .monospacedDigit()
                        
                        Text("\\(entry.sessionType) Session")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\\(entry.todaySessionsCount)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        
                        Text("Sessions Today")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
            }
            
            // Right side - Progress or quick actions
            VStack(spacing: 12) {
                if entry.isActive {
                    // Progress circle
                    ZStack {
                        Circle()
                            .stroke(.gray.opacity(0.2), lineWidth: 6)
                        
                        Circle()
                            .trim(from: 0, to: 0.7) // Example progress
                            .stroke(.blue, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        
                        Text("70%")
                            .font(.caption)
                            .fontWeight(.bold)
                    }
                    .frame(width: 60, height: 60)
                } else {
                    // Quick start buttons
                    VStack(spacing: 8) {
                        Button(intent: QuickStartIntent()) {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("25m")
                            }
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                        .buttonStyle(.plain)
                        
                        Button(intent: QuickBreakIntent()) {
                            HStack {
                                Image(systemName: "pause.fill")
                                Text("5m")
                            }
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.blue.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - App Intents

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Configuration"
    static var description = IntentDescription("Configure your focus widget.")
    
    @Parameter(title: "Widget Size", default: .medium)
    var widgetSize: WidgetSize
}

enum WidgetSize: String, AppEnum {
    case small = "small"
    case medium = "medium"
    
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Widget Size")
    static var caseDisplayRepresentations: [WidgetSize: DisplayRepresentation] = [
        .small: "Small",
        .medium: "Medium"
    ]
}

struct QuickStartIntent: AppIntent {
    static var title: LocalizedStringResource = "Quick Start Focus"
    static var description = IntentDescription("Start a 25-minute focus session")
    
    func perform() async throws -> some IntentResult {
        // This would integrate with the main app to start a timer
        return .result()
    }
}

struct QuickBreakIntent: AppIntent {
    static var title: LocalizedStringResource = "Quick Break"
    static var description = IntentDescription("Start a 5-minute break")
    
    func perform() async throws -> some IntentResult {
        // This would integrate with the main app to start a break
        return .result()
    }
}

#Preview(as: .systemSmall) {
    FocusCageWidget()
} timeline: {
    SimpleEntry(date: .now, configuration: .init(), isActive: false, timeRemaining: 25*60, sessionType: "Focus", todaySessionsCount: 3)
    SimpleEntry(date: .now, configuration: .init(), isActive: true, timeRemaining: 15*60, sessionType: "Focus", todaySessionsCount: 3)
}

#Preview(as: .systemMedium) {
    FocusCageWidget()
} timeline: {
    SimpleEntry(date: .now, configuration: .init(), isActive: false, timeRemaining: 25*60, sessionType: "Focus", todaySessionsCount: 3)
    SimpleEntry(date: .now, configuration: .init(), isActive: true, timeRemaining: 15*60, sessionType: "Focus", todaySessionsCount: 3)
}