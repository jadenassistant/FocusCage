import SwiftUI
import SwiftData

struct InsightsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var insights: [FocusInsight]
    @Query private var sessions: [FocusSession]
    @StateObject private var insightGenerator = InsightGenerator()
    @State private var isGenerating = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with generation button
                    headerSection
                    
                    if insights.isEmpty && !isGenerating {
                        emptyStateView
                    } else {
                        // Insights list
                        insightsList
                    }
                }
                .padding()
            }
            .navigationTitle("AI Insights")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await generateInsights()
            }
        }
        .onAppear {
            insightGenerator.setModelContext(modelContext)
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Personalized Insights")
                        .font(.headline)
                    
                    Text("AI-powered analysis of your focus patterns")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: {
                    Task {
                        await generateInsights()
                    }
                }) {
                    HStack(spacing: 6) {
                        if isGenerating {
                            ProgressView()
                                .scaleEffect(0.7)
                        } else {
                            Image(systemName: "brain.head.profile")
                        }
                        Text(isGenerating ? "Analyzing" : "Generate")
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.blue.opacity(0.1))
                    )
                    .foregroundColor(.blue)
                }
                .disabled(isGenerating || sessions.count < 3)
            }
            
            if sessions.count < 3 {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.orange)
                    Text("Complete at least 3 sessions to generate insights")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.orange.opacity(0.1))
                )
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Insights Yet")
                .font(.headline)
            
            Text("Complete a few focus sessions and tap 'Generate' to get personalized AI insights about your productivity patterns.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if sessions.count >= 3 {
                Button(action: {
                    Task {
                        await generateInsights()
                    }
                }) {
                    Text("Generate First Insights")
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.blue)
                        )
                }
            }
        }
        .padding(.top, 60)
    }
    
    private var insightsList: some View {
        LazyVStack(spacing: 16) {
            ForEach(sortedInsights, id: \\.id) { insight in
                InsightCard(insight: insight)
            }
        }
    }
    
    private var sortedInsights: [FocusInsight] {
        insights.sorted { $0.generatedAt > $1.generatedAt }
    }
    
    @MainActor
    private func generateInsights() async {
        guard sessions.count >= 3 else { return }
        
        isGenerating = true
        
        do {
            let newInsights = await insightGenerator.generateInsights(from: sessions)
            
            for insight in newInsights {
                modelContext.insert(insight)
            }
            
            try modelContext.save()
        } catch {
            print("Error generating insights: \\(error)")
        }
        
        isGenerating = false
    }
}

struct InsightCard: View {
    let insight: FocusInsight
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: insight.insightType.icon)
                    .foregroundColor(insight.insightType.color)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(insight.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 8) {
                        Text(insight.insightType.displayName)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(insight.insightType.color.opacity(0.2))
                            )
                            .foregroundColor(insight.insightType.color)
                        
                        Text("\\(insight.dataPoints) sessions")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack {
                    ConfidenceIndicator(confidence: insight.confidence)
                    
                    Text(insight.generatedAt, style: .relative)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(insight.message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            
            if !insight.isRead {
                HStack {
                    Spacer()
                    Circle()
                        .fill(.blue)
                        .frame(width: 8, height: 8)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.gray.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(insight.insightType.color.opacity(0.3), lineWidth: !insight.isRead ? 2 : 0)
                )
        )
        .onTapGesture {
            if !insight.isRead {
                insight.isRead = true
                // Save context if needed
            }
        }
    }
}

struct ConfidenceIndicator: View {
    let confidence: Double
    
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                ForEach(0..<5) { index in
                    Rectangle()
                        .fill(index < Int(confidence * 5) ? .green : .gray.opacity(0.3))
                        .frame(width: 3, height: 8)
                }
            }
            
            Text("\\(Int(confidence * 100))%")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - AI Insight Generator

@MainActor
class InsightGenerator: ObservableObject {
    private var modelContext: ModelContext?
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    func generateInsights(from sessions: [FocusSession]) async -> [FocusInsight] {
        // Filter recent sessions (last 30 days)
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        let recentSessions = sessions.filter { $0.startTime >= thirtyDaysAgo }
        
        guard recentSessions.count >= 3 else { return [] }
        
        var insights: [FocusInsight] = []
        
        // Generate different types of insights
        insights.append(contentsOf: await generateProductivityInsights(from: recentSessions))
        insights.append(contentsOf: await generatePatternInsights(from: recentSessions))
        insights.append(contentsOf: await generateRecommendationInsights(from: recentSessions))
        insights.append(contentsOf: await generateAchievementInsights(from: recentSessions))
        
        return insights
    }
    
    private func generateProductivityInsights(from sessions: [FocusSession]) async -> [FocusInsight] {
        var insights: [FocusInsight] = []
        
        // Calculate completion rate
        let completionRate = Double(sessions.filter { $0.isCompleted }.count) / Double(sessions.count)
        
        if completionRate >= 0.8 {
            insights.append(FocusInsight(
                type: .productivity,
                title: "Excellent Focus Consistency",
                message: "You're completing \\(Int(completionRate * 100))% of your focus sessions! This shows strong commitment to your goals.",
                confidence: 0.9,
                dataPoints: sessions.count
            ))
        } else if completionRate < 0.5 {
            insights.append(FocusInsight(
                type: .recommendations,
                title: "Try Shorter Sessions",
                message: "Your completion rate is \\(Int(completionRate * 100))%. Consider starting with shorter 15-minute sessions to build momentum.",
                confidence: 0.8,
                dataPoints: sessions.count
            ))
        }
        
        // Calculate average session length
        let avgDuration = sessions.reduce(0) { $0 + $1.actualDuration } / Double(sessions.count)
        let avgMinutes = Int(avgDuration / 60)
        
        if avgMinutes > 45 {
            insights.append(FocusInsight(
                type: .patterns,
                title: "Long Focus Sessions",
                message: "Your average session is \\(avgMinutes) minutes. You have impressive focus stamina!",
                confidence: 0.85,
                dataPoints: sessions.count
            ))
        }
        
        return insights
    }
    
    private func generatePatternInsights(from sessions: [FocusSession]) async -> [FocusInsight] {
        var insights: [FocusInsight] = []
        
        // Analyze time patterns
        let calendar = Calendar.current
        let hourCounts = Dictionary(grouping: sessions) { session in
            calendar.component(.hour, from: session.startTime)
        }.mapValues { $0.count }
        
        if let peakHour = hourCounts.max(by: { $0.value < $1.value }) {
            let timeFormatter = DateFormatter()
            timeFormatter.timeStyle = .short
            
            let peakTime = calendar.date(bySettingHour: peakHour.key, minute: 0, second: 0, of: Date()) ?? Date()
            
            insights.append(FocusInsight(
                type: .patterns,
                title: "Peak Focus Time Identified",
                message: "You focus best around \\(timeFormatter.string(from: peakTime)). \\(peakHour.value) of your sessions start during this hour.",
                confidence: 0.7,
                dataPoints: sessions.count
            ))
        }
        
        // Analyze day patterns
        let weekdayGroups = Dictionary(grouping: sessions) { session in
            calendar.component(.weekday, from: session.startTime)
        }
        
        let workdaySessions = weekdayGroups.values.flatMap { $0 }.filter { session in
            let weekday = calendar.component(.weekday, from: session.startTime)
            return weekday >= 2 && weekday <= 6 // Monday to Friday
        }
        
        if Double(workdaySessions.count) / Double(sessions.count) > 0.7 {
            insights.append(FocusInsight(
                type: .patterns,
                title: "Weekday Focus Champion",
                message: "\\(Int(Double(workdaySessions.count) / Double(sessions.count) * 100))% of your sessions happen on weekdays. You're building great work habits!",
                confidence: 0.8,
                dataPoints: sessions.count
            ))
        }
        
        return insights
    }
    
    private func generateRecommendationInsights(from sessions: [FocusSession]) async -> [FocusInsight] {
        var insights: [FocusInsight] = []
        
        // Check break usage
        let breakSessions = sessions.filter { $0.sessionType != .focus }
        let breakRatio = Double(breakSessions.count) / Double(sessions.count)
        
        if breakRatio < 0.2 {
            insights.append(FocusInsight(
                type: .recommendations,
                title: "Take More Breaks",
                message: "Only \\(Int(breakRatio * 100))% of your sessions are breaks. Regular breaks can improve overall focus quality.",
                confidence: 0.75,
                dataPoints: sessions.count
            ))
        }
        
        // Check for streaks
        let sortedSessions = sessions.sorted { $0.startTime < $1.startTime }
        var currentStreak = 0
        var longestStreak = 0
        
        for session in sortedSessions {
            if session.isCompleted {
                currentStreak += 1
                longestStreak = max(longestStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }
        
        if longestStreak >= 5 {
            insights.append(FocusInsight(
                type: .achievements,
                title: "Streak Master!",
                message: "Your longest completion streak is \\(longestStreak) sessions. Consistency is key to building lasting habits.",
                confidence: 1.0,
                dataPoints: longestStreak
            ))
        }
        
        return insights
    }
    
    private func generateAchievementInsights(from sessions: [FocusSession]) async -> [FocusInsight] {
        var insights: [FocusInsight] = []
        
        let totalFocusTime = sessions.filter { $0.sessionType == .focus }.reduce(0) { $0 + $1.actualDuration }
        let totalHours = totalFocusTime / 3600
        
        if totalHours >= 10 {
            insights.append(FocusInsight(
                type: .achievements,
                title: "Focus Marathon",
                message: "You've completed \\(Int(totalHours)) hours of focused work! That's equivalent to more than a full workday.",
                confidence: 1.0,
                dataPoints: sessions.count
            ))
        }
        
        if sessions.count >= 50 {
            insights.append(FocusInsight(
                type: .achievements,
                title: "Session Veteran",
                message: "\\(sessions.count) sessions completed! You're building a serious focus practice.",
                confidence: 1.0,
                dataPoints: sessions.count
            ))
        }
        
        return insights
    }
}