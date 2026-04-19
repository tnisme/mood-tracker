import Foundation
import UserNotifications

final class NotificationManager {
    private let notificationCenter: UNUserNotificationCenter
    private let reminderIdentifier = "daily-mood-reminder"

    init(notificationCenter: UNUserNotificationCenter = .current()) {
        self.notificationCenter = notificationCenter
    }

    func requestAuthorization() async throws -> Bool {
        try await notificationCenter.requestAuthorization(options: [.alert, .badge, .sound])
    }

    func scheduleDailyReminder(hour: Int = 22, minute: Int = 0) async throws {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [reminderIdentifier])

        var components = DateComponents()
        components.hour = hour
        components.minute = minute

        let content = UNMutableNotificationContent()
        content.title = "Log your mood"
        content.body = "Take a moment to record how you're feeling today."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: reminderIdentifier,
            content: content,
            trigger: trigger
        )

        try await notificationCenter.add(request)
    }
}
