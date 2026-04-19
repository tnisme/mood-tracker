import SwiftData
import SwiftUI

struct MoodTrackerRootView: View {
    private enum Tab {
        case today
        case history
    }

    @Environment(\.modelContext) private var modelContext
    @State private var didConfigureNotifications = false
    @State private var selectedTab: Tab = .today
    private let notificationManager = NotificationManager()

    var body: some View {
        let repository = SwiftDataMoodRepository(modelContext: modelContext)

        TabView(selection: $selectedTab) {
            MoodInputView(
                repository: repository,
                onMoodSaved: {
                    selectedTab = .history
                },
                onCancel: {
                    selectedTab = .history
                }
            )
                .tag(Tab.today)
                .tabItem {
                    Label("Today", systemImage: "face.smiling")
                }

            DashboardView(repository: repository) {
                selectedTab = .today
            }
                .tag(Tab.history)
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
        }
        .task {
            guard !didConfigureNotifications else {
                return
            }

            didConfigureNotifications = true
            await configureNotifications()
        }
    }

    private func configureNotifications() async {
        do {
            let granted = try await notificationManager.requestAuthorization()

            guard granted else {
                return
            }

            try await notificationManager.scheduleDailyReminder()
        } catch {
            assertionFailure("Failed to configure notifications: \(error)")
        }
    }
}
