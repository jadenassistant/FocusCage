import SwiftUI

struct SettingsView: View {
    @AppStorage("defaultFocusDuration") private var defaultFocusDuration: Double = 25 * 60
    @AppStorage("defaultShortBreak") private var defaultShortBreak: Double = 5 * 60
    @AppStorage("defaultLongBreak") private var defaultLongBreak: Double = 15 * 60
    @AppStorage("enableNotifications") private var enableNotifications = true
    @AppStorage("enableLiveActivities") private var enableLiveActivities = true
    @AppStorage("enableAppBlocking") private var enableAppBlocking = false
    @AppStorage("autoStartBreaks") private var autoStartBreaks = true
    @AppStorage("selectedTheme") private var selectedTheme = "blue"
    @State private var showingPremiumSheet = false
    
    var body: some View {
        NavigationView {
            Form {
                // Timer Settings
                Section("Timer Settings") {
                    DurationSettingRow(
                        title: "Focus Duration",
                        duration: $defaultFocusDuration,
                        range: 5*60...120*60 // 5 minutes to 2 hours
                    )
                    
                    DurationSettingRow(
                        title: "Short Break",
                        duration: $defaultShortBreak,
                        range: 1*60...30*60 // 1-30 minutes
                    )
                    
                    DurationSettingRow(
                        title: "Long Break",
                        duration: $defaultLongBreak,
                        range: 5*60...60*60 // 5-60 minutes
                    )
                    
                    Toggle("Auto-start breaks", isOn: $autoStartBreaks)
                }
                
                // Notifications & Live Activities
                Section("Notifications") {
                    Toggle("Enable notifications", isOn: $enableNotifications)
                    Toggle("Live Activities", isOn: $enableLiveActivities)
                }
                
                // Premium Features
                Section("Premium Features") {
                    FeatureRow(
                        title: "App Blocking",
                        subtitle: "Block distracting apps during focus sessions",
                        icon: "iphone.slash",
                        isEnabled: $enableAppBlocking,
                        isPremium: true,
                        showPremium: $showingPremiumSheet
                    )
                    
                    FeatureRow(
                        title: "AI Insights",
                        subtitle: "Personalized focus pattern analysis",
                        icon: "brain.head.profile",
                        isEnabled: .constant(true), // Always enabled for demo
                        isPremium: true,
                        showPremium: $showingPremiumSheet
                    )
                    
                    FeatureRow(
                        title: "Custom Themes",
                        subtitle: "Personalize your timer appearance",
                        icon: "paintpalette",
                        isEnabled: .constant(true),
                        isPremium: true,
                        showPremium: $showingPremiumSheet
                    )
                }
                
                // Theme Selection
                Section("Appearance") {
                    ThemeSelector(selectedTheme: $selectedTheme)
                }
                
                // Data & Privacy
                Section("Data & Privacy") {
                    NavigationLink("Export Data") {
                        ExportDataView()
                    }
                    
                    Button("Reset All Data") {
                        // Would show confirmation dialog
                    }
                    .foregroundColor(.red)
                }
                
                // Support & Info
                Section("Support") {
                    Link("Privacy Policy", destination: URL(string: "https://focuscage.app/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://focuscage.app/terms")!)
                    Link("Contact Support", destination: URL(string: "mailto:support@focuscage.app")!)
                    
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingPremiumSheet) {
            PremiumUpgradeView()
        }
    }
}

struct DurationSettingRow: View {
    let title: String
    @Binding var duration: Double
    let range: ClosedRange<Double>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                Spacer()
                Text("\\(Int(duration / 60)) min")
                    .foregroundColor(.secondary)
            }
            
            Slider(value: $duration, in: range, step: 60) // 1 minute steps
                .accentColor(.blue)
        }
    }
}

struct FeatureRow: View {
    let title: String
    let subtitle: String
    let icon: String
    @Binding var isEnabled: Bool
    let isPremium: Bool
    @Binding var showPremium: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(title)
                    if isPremium {
                        Text("PRO")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(.orange)
                            )
                            .foregroundColor(.white)
                    }
                }
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isPremium && !isProUser {
                Button("Upgrade") {
                    showPremium = true
                }
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(.orange)
                )
                .foregroundColor(.white)
            } else {
                Toggle("", isOn: $isEnabled)
                    .disabled(isPremium && !isProUser)
            }
        }
    }
    
    // For demo purposes, always return true
    private var isProUser: Bool {
        true
    }
}

struct ThemeSelector: View {
    @Binding var selectedTheme: String
    
    private let themes = [
        ("blue", "Blue", Color.blue),
        ("purple", "Purple", Color.purple),
        ("green", "Green", Color.green),
        ("orange", "Orange", Color.orange),
        ("pink", "Pink", Color.pink),
        ("red", "Red", Color.red)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Theme")
                .font(.subheadline)
                .fontWeight(.medium)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(themes, id: \\.0) { theme in
                    Button(action: {
                        selectedTheme = theme.0
                    }) {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(theme.2)
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: selectedTheme == theme.0 ? 3 : 0)
                                )
                            
                            Text(theme.1)
                                .font(.caption)
                                .foregroundColor(.primary)
                        }
                    }
                }
            }
        }
    }
}

struct ExportDataView: View {
    @State private var isExporting = false
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("Export Your Data")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Download your focus session history and insights as a CSV file.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: {
                exportData()
            }) {
                HStack {
                    if isExporting {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "square.and.arrow.up")
                    }
                    Text(isExporting ? "Exporting..." : "Export Data")
                }
                .foregroundColor(.white)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.blue)
                )
            }
            .disabled(isExporting)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Export Data")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func exportData() {
        isExporting = true
        
        // Simulate export process
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isExporting = false
            // Would implement actual CSV export here
        }
    }
}

struct PremiumUpgradeView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    VStack(spacing: 8) {
                        Text("FocusCage Pro")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Unlock the full potential of your focus")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                // Features list
                VStack(spacing: 20) {
                    FeatureBenefit(
                        icon: "iphone.slash",
                        title: "App Blocking",
                        description: "Block distracting apps during focus sessions"
                    )
                    
                    FeatureBenefit(
                        icon: "brain.head.profile",
                        title: "AI Insights",
                        description: "Personalized analysis of your focus patterns"
                    )
                    
                    FeatureBenefit(
                        icon: "paintpalette",
                        title: "Custom Themes",
                        description: "Personalize your timer with beautiful themes"
                    )
                    
                    FeatureBenefit(
                        icon: "infinity",
                        title: "Unlimited Sessions",
                        description: "No daily session limits"
                    )
                }
                
                Spacer()
                
                // Pricing
                VStack(spacing: 16) {
                    VStack(spacing: 4) {
                        Text("$2.99/month")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Cancel anytime")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Button(action: {
                        // Would implement purchase logic
                        dismiss()
                    }) {
                        Text("Start Free Trial")
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.blue)
                            )
                    }
                    
                    Text("3-day free trial, then $2.99/month")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureBenefit: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    SettingsView()
}