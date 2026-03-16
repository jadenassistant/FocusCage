# FocusCage - Build Instructions

## 🎯 What is FocusCage?

FocusCage is an AI-powered focus timer app built for iOS 16.2+ with the following features:

- ⏱️ **Smart Timer** - Pomodoro-style focus sessions with customizable durations
- 🏝️ **Live Activities** - Dynamic Island and Lock Screen integration 
- 🧠 **AI Insights** - On-device Foundation Models analyze your focus patterns
- 🚫 **App Blocking** - Block distracting apps during focus sessions (Premium)
- 📊 **Beautiful Stats** - Track your progress with charts and trends
- 🎨 **Custom Themes** - Personalize your timer appearance
- 📱 **Home Screen Widgets** - Quick access to start sessions

## 🚀 Building in Xcode

### Prerequisites
- Xcode 16.3+ with iOS 16.2+ SDK
- Apple Developer Account (for device testing and App Store submission)
- macOS 14.0+ (for Xcode 16.3)

### Step 1: Create the Xcode Project
1. Open Xcode
2. Create New Project → iOS → App
3. Fill in details:
   - **Product Name:** FocusCage
   - **Bundle Identifier:** com.jadenai.focuscage
   - **Language:** Swift  
   - **Interface:** SwiftUI
   - **Use Core Data:** ❌ (we use SwiftData)

### Step 2: Add Target Dependencies
Add these frameworks to your project:
- `SwiftUI` (included)
- `SwiftData` (for data persistence)
- `WidgetKit` (for home screen widgets)
- `ActivityKit` (for Live Activities)
- `UserNotifications` (for timer notifications)
- `FamilyControls` (for app blocking - requires special entitlement)
- `Charts` (for statistics visualizations)

### Step 3: Copy Source Files
Copy all the `.swift` files from this directory structure into your Xcode project:

```
FocusCage/
├── FocusCageApp.swift                 (Main app)
├── Models/
│   ├── FocusSession.swift            (Data models)
│   └── FocusInsight.swift
├── Services/
│   └── TimerManager.swift            (Core timer logic)
├── Views/
│   ├── ContentView.swift             (Main UI)
│   ├── StatsView.swift               (Statistics)
│   ├── InsightsView.swift            (AI insights)
│   └── SettingsView.swift            (Settings)
├── Activities/
│   └── FocusTimerAttributes.swift    (Live Activities)
├── Intents/
│   └── TimerIntents.swift            (App Intents)
└── Info.plist

FocusCageWidget/
└── FocusCageWidget.swift             (Widget extension)
```

### Step 4: Add Widget Extension
1. File → New → Target
2. Choose "Widget Extension"
3. Name it "FocusCageWidget"
4. Copy the widget source code

### Step 5: Configure Entitlements
Add these capabilities in Xcode → Signing & Capabilities:
- **App Groups** (for widget data sharing)
- **Family Controls** (for app blocking - requires approval)
- **Background Modes** → Background App Refresh

### Step 6: Build & Run
1. Select your target device or simulator
2. ⌘+R to build and run
3. Test core timer functionality
4. Test Live Activities on a real device (doesn't work in simulator)
5. Test widgets on home screen

## 📱 Testing Checklist

### Core Features
- [ ] Start/pause/stop timer
- [ ] Switch between focus/break sessions
- [ ] Timer notifications work
- [ ] Live Activities appear on Dynamic Island
- [ ] Lock Screen Live Activities work
- [ ] Widgets display correctly
- [ ] Stats charts show data
- [ ] AI insights generate after 3+ sessions
- [ ] Settings save preferences

### Premium Features (if enabled)
- [ ] App blocking works during sessions
- [ ] Custom themes apply correctly
- [ ] Export data functionality

## 🎨 Customization

### Adding New Themes
Edit `SettingsView.swift` and add new theme colors to the `themes` array:

```swift
("newcolor", "New Color", Color.mint)
```

### Modifying Default Durations
Edit the default values in `SessionType.swift`:

```swift
var defaultDuration: TimeInterval {
    switch self {
    case .focus: return 25 * 60        // 25 minutes
    case .shortBreak: return 5 * 60    // 5 minutes  
    case .longBreak: return 15 * 60    // 15 minutes
    }
}
```

### Adding New Session Types
1. Add new cases to `SessionType` enum
2. Update UI to show new options
3. Add appropriate colors and icons

## 🚢 App Store Preparation

### 1. App Store Connect Setup
1. Create new app in App Store Connect
2. Fill in metadata, descriptions, keywords
3. Upload screenshots (include Live Activities!)
4. Set pricing ($2.99/month recommended)

### 2. Build for Release
1. Archive the project (Product → Archive)
2. Validate the archive
3. Upload to App Store Connect
4. Submit for review

### 3. Marketing Assets
- App Icon (1024x1024)
- Screenshots showing Live Activities
- App Preview video (optional but recommended)

## 💰 Monetization

The app is designed with a freemium model:
- **Free:** 3 focus sessions per day
- **Pro ($2.99/month):** Unlimited sessions, AI insights, app blocking, themes

Implement using StoreKit 2 or RevenueCat for easier subscription management.

## 🔧 Troubleshooting

**Live Activities not working?**
- Test on real device (not simulator)
- Check that ActivityKit is properly imported
- Verify Live Activities entitlement is enabled

**App blocking not working?**
- FamilyControls requires special approval from Apple
- Submit detailed explanation of usage in App Store review notes
- Consider making this feature optional until approval

**Widgets not updating?**
- Check timeline generation in widget provider
- Verify shared data container is configured
- Test widget refresh in Widget Gallery

**Foundation Models not working?**
- iOS 16.2+ required for Foundation Models framework
- Models run on-device only
- Check device compatibility (A12 Bionic or later)

## 📈 Analytics Recommendations

Track these key metrics for product improvement:
- Session completion rate
- Daily/weekly active users  
- Premium conversion rate
- Widget usage frequency
- Most used session durations

Use privacy-first analytics like TelemetryDeck.

## 🎯 Next Steps

After building the basic app:
1. **Polish UI/UX** based on user testing
2. **Add more AI insights** - sleep correlation, productivity patterns
3. **Social features** - share progress with friends
4. **Apple Watch app** - control timer from wrist
5. **Siri Shortcuts** - voice control for starting sessions
6. **Focus Modes integration** - tie into iOS Focus Modes

---

Built with ❤️ for the iOS App Factory project. Questions? Check the GitHub issues or contact support.