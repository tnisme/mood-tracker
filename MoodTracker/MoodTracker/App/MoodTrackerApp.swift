import SwiftUI
import SwiftData

@main
struct MoodTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            MoodTrackerRootView()
        }
        .modelContainer(PersistenceController.sharedModelContainer)
    }
}
