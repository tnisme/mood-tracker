import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    LabeledContent("Daily reminder", value: "10:00 PM")
                    Text("Reminder time will be configurable in a later iteration.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
