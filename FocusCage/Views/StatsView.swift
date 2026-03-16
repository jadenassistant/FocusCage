import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [FocusSession]
    @State private var selectedPeriod: StatsPeriod = .week
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Period selector
                    periodSelector
                    
                    // Quick stats cards
                    quickStatsGrid
                    
                    // Focus trend chart
                    focusTrendChart
                    
                    // Session breakdown
                    sessionBreakdown
                    
                    // Recent sessions list
                    recentSessionsList
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(StatsPeriod.allCases, id: \\.self) { period in
                Button(action: {
                    selectedPeriod = period
                }) {
                    Text(period.displayName)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedPeriod == period ? .blue : Color.clear)
                        )
                        .foregroundColor(selectedPeriod == period ? .white : .primary)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.gray.opacity(0.1))
        )
    }
    
    private var quickStatsGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
            StatCard(
                title: "Total Sessions",
                value: "\\(filteredSessions.count)",
                icon: "timer",
                color: .blue
            )
            
            StatCard(
                title: "Focus Time",
                value: formatTotalTime(filteredSessions.reduce(0) { $0 + $1.actualDuration }),
                icon: "brain.head.profile",
                color: .purple
            )
            
            StatCard(
                title: "Avg. Session",
                value: formatAverageTime(),
                icon: "chart.line.uptrend.xyaxis",
                color: .green
            )
            
            StatCard(
                title: "Completion Rate",
                value: "\\(Int(completionRate * 100))%",
                icon: "checkmark.circle.fill",
                color: .orange
            )
        }
    }
    
    private var focusTrendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Focus Trend")
                .font(.headline)
            
            Chart(chartData) { dataPoint in
                LineMark(
                    x: .value("Date", dataPoint.date),
                    y: .value("Hours", dataPoint.hours)
                )
                .foregroundStyle(.blue)
                
                AreaMark(
                    x: .value("Date", dataPoint.date),
                    y: .value("Hours", dataPoint.hours)
                )
                .foregroundStyle(.blue.opacity(0.2))
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel(format: .dateTime.month().day(), centered: true)
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.gray.opacity(0.05))
        )
    }
    
    private var sessionBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Types")
                .font(.headline)
            
            VStack(spacing: 8) {
                ForEach(SessionType.allCases, id: \\.self) { type in
                    let typeSessionsCount = filteredSessions.filter { $0.sessionType == type }.count
                    let percentage = filteredSessions.isEmpty ? 0 : Double(typeSessionsCount) / Double(filteredSessions.count)
                    
                    HStack {
                        Circle()
                            .fill(type.color)
                            .frame(width: 12, height: 12)
                        
                        Text(type.displayName)
                            .font(.subheadline)
                        
                        Spacer()
                        
                        Text("\\(typeSessionsCount)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Text("(\\(Int(percentage * 100))%)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    ProgressView(value: percentage)
                        .progressViewStyle(LinearProgressViewStyle(tint: type.color))
                        .scaleEffect(x: 1, y: 0.5)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.gray.opacity(0.05))
        )
    }
    
    private var recentSessionsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Sessions")
                .font(.headline)
            
            LazyVStack(spacing: 8) {
                ForEach(Array(filteredSessions.prefix(10).enumerated()), id: \\.element.id) { index, session in
                    SessionRow(session: session)
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var filteredSessions: [FocusSession] {
        let calendar = Calendar.current
        let now = Date()
        
        return sessions.filter { session in
            switch selectedPeriod {
            case .day:
                return calendar.isDate(session.startTime, inSameDayAs: now)
            case .week:
                return session.startTime >= calendar.date(byAdding: .day, value: -7, to: now) ?? now
            case .month:
                return session.startTime >= calendar.date(byAdding: .month, value: -1, to: now) ?? now
            case .year:
                return session.startTime >= calendar.date(byAdding: .year, value: -1, to: now) ?? now
            }
        }.sorted { $0.startTime > $1.startTime }
    }
    
    private var completionRate: Double {
        guard !filteredSessions.isEmpty else { return 0 }
        let completedSessions = filteredSessions.filter { $0.isCompleted }
        return Double(completedSessions.count) / Double(filteredSessions.count)
    }
    
    private var chartData: [ChartDataPoint] {
        let calendar = Calendar.current
        let today = Date()
        
        var dataPoints: [ChartDataPoint] = []
        
        for i in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let dayStart = calendar.startOfDay(for: date)
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart
            
            let daySessions = sessions.filter { session in
                session.startTime >= dayStart && session.startTime < dayEnd
            }
            
            let totalHours = daySessions.reduce(0) { $0 + $1.actualDuration } / 3600
            dataPoints.append(ChartDataPoint(date: dayStart, hours: totalHours))
        }
        
        return dataPoints
    }
    
    // MARK: - Helper Methods
    
    private func formatTotalTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = (Int(timeInterval) % 3600) / 60
        
        if hours > 0 {
            return "\\(hours)h \\(minutes)m"
        } else {
            return "\\(minutes)m"
        }
    }
    
    private func formatAverageTime() -> String {
        guard !filteredSessions.isEmpty else { return "0m" }
        let averageTime = filteredSessions.reduce(0) { $0 + $1.actualDuration } / Double(filteredSessions.count)
        return formatTotalTime(averageTime)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.gray.opacity(0.05))
        )
    }
}

struct SessionRow: View {
    let session: FocusSession
    
    var body: some View {
        HStack {
            Circle()
                .fill(session.sessionType.color)
                .frame(width: 8, height: 8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(session.sessionType.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(session.startTime, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(formatDuration(session.actualDuration))
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if session.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                } else {
                    Text("Incomplete")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDuration(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        return "\\(minutes)m"
    }
}

struct ChartDataPoint {
    let date: Date
    let hours: Double
}

enum StatsPeriod: CaseIterable {
    case day, week, month, year
    
    var displayName: String {
        switch self {
        case .day: return "Today"
        case .week: return "Week"
        case .month: return "Month"
        case .year: return "Year"
        }
    }
}