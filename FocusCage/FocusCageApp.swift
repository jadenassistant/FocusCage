import SwiftUI
import SwiftData

@main
struct FocusCageApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [FocusSession.self, FocusInsight.self])
    }
}