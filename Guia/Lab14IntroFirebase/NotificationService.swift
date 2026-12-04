import Foundation
import UIKit
import UserNotifications

@MainActor
struct NotificationService {
    private let center = UNUserNotificationCenter.current()

    func requestPermission() async throws -> Bool {
        let allowed = try await center.requestAuthorization(options: [.alert, .badge, .sound])
        if allowed { UIApplication.shared.registerForRemoteNotifications() }
        return allowed
    }

    func sendLocal(title: String, subtitle: String, body: String) async throws -> Bool {
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return false
        }
        let content = UNMutableNotificationContent()
        content.title = title
        content.subtitle = subtitle
        content.body = body
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        try await center.add(request)
        return true
    }
}
