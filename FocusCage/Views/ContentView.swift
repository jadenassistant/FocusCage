import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var timerManager = TimerManager()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            TimerView()
                .tabItem {
                    Image(systemName: "timer")
                    Text("Timer")
                }
                .tag(0)
            
            StatsView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Stats")
                }
                .tag(1)
            
            InsightsView()
                .tabItem {
                    Image(systemName: "brain.head.profile")
                    Text("AI Insights")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(3)
        }
        .environmentObject(timerManager)
        .onAppear {
            timerManager.setModelContext(modelContext)
        }
    }
}

struct TimerView: View {
    @EnvironmentObject var timerManager: TimerManager
    @State private var showingSessionPicker = false
    @State private var selectedDuration: TimeInterval = 25 * 60
    
    private let durations: [TimeInterval] = [
        15 * 60, 25 * 60, 30 * 60, 45 * 60, 60 * 60
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // Main timer circle
                ZStack {
                    // Background circle
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                        .frame(width: 280, height: 280)
                    
                    // Progress circle
                    Circle()
                        .trim(from: 0, to: timerManager.progressPercentage)
                        .stroke(
                            timerManager.sessionType.color,
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 280, height: 280)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.3), value: timerManager.progressPercentage)
                    
                    // Timer content
                    VStack(spacing: 12) {
                        Text(timerManager.sessionType.displayName)
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text(timerManager.formatTime(timerManager.timeRemaining))
                            .font(.system(size: 48, weight: .bold, design: .monospaced))
                            .foregroundColor(.primary)
                        
                        if timerManager.isRunning {
                            Text(timerManager.isPaused ? "Paused" : "Focusing")
                                .font(.subheadline)
                                .foregroundColor(timerManager.isPaused ? .orange : .green)
                        }
                    }
                }
                
                Spacer()
                
                // Session type picker
                if !timerManager.isRunning {
                    sessionTypePicker
                    durationPicker
                }
                
                // Control buttons
                controlButtons
                
                Spacer()
            }
            .padding()
            .navigationTitle("FocusCage")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var sessionTypePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Session Type")
                .font(.headline)
            
            HStack(spacing: 12) {
                ForEach(SessionType.allCases, id: \\.self) { type in
                    Button(action: {
                        timerManager.sessionType = type
                        selectedDuration = type.defaultDuration
                    }) {
                        VStack(spacing: 4) {
                            Circle()
                                .fill(type.color)
                                .frame(width: 12, height: 12)
                            Text(type.displayName)
                                .font(.caption)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(timerManager.sessionType == type ? type.color.opacity(0.2) : Color.clear)
                        )
                        .foregroundColor(timerManager.sessionType == type ? type.color : .primary)
                    }
                }
            }
        }
    }
    
    private var durationPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Duration")
                .font(.headline)
            
            HStack(spacing: 8) {
                ForEach(durations, id: \\.self) { duration in
                    Button(action: {
                        selectedDuration = duration
                        timerManager.customDuration = duration
                        timerManager.timeRemaining = duration
                    }) {
                        Text("\\(Int(duration / 60))m")
                            .font(.caption)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedDuration == duration ? timerManager.sessionType.color.opacity(0.2) : Color.gray.opacity(0.1))
                            )
                            .foregroundColor(selectedDuration == duration ? timerManager.sessionType.color : .primary)
                    }
                }
            }
        }
    }
    
    private var controlButtons: some View {
        HStack(spacing: 20) {
            if timerManager.isRunning {
                Button(action: {
                    if timerManager.isPaused {
                        timerManager.resumeTimer()
                    } else {
                        timerManager.pauseTimer()
                    }
                }) {
                    Image(systemName: timerManager.isPaused ? "play.fill" : "pause.fill")
                        .font(.title2)
                        .frame(width: 60, height: 60)
                        .background(Circle().fill(.blue))
                        .foregroundColor(.white)
                }
                
                Button(action: {
                    timerManager.stopTimer()
                }) {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                        .frame(width: 60, height: 60)
                        .background(Circle().fill(.red))
                        .foregroundColor(.white)
                }
            } else {
                Button(action: {
                    timerManager.startTimer(duration: selectedDuration, type: timerManager.sessionType)
                }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Start")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(timerManager.sessionType.color)
                    )
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [FocusSession.self, FocusInsight.self])
}