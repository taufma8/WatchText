import Foundation
import UserNotifications

class NotificationScheduler: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationScheduler()

    private let categoryID = "ALARM_CATEGORY"
    private let sendActionID = "SEND_MESSAGE"

    func requestPermissionAndRegister() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
        registerCategories()
    }

    func registerCategories() {
        let sendAction = UNNotificationAction(
            identifier: sendActionID,
            title: "Send Message",
            options: [.foreground]
        )
        let category = UNNotificationCategory(
            identifier: categoryID,
            actions: [sendAction],
            intentIdentifiers: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    func schedule(at date: Date, phone: String, message: String) {
        let content = UNMutableNotificationContent()
        content.title = "Alarm"
        content.body = "Tap to send your message to \(phone)"
        content.sound = .defaultCritical
        content.categoryIdentifier = categoryID
        content.userInfo = ["phone": phone, "message": message]

        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    // User tapped "Send Message" on the notification
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.actionIdentifier == sendActionID {
            let info = response.notification.request.content.userInfo
            let phone = info["phone"] as? String ?? ""
            let message = info["message"] as? String ?? ""
            WatchSessionManager.shared.sendTriggerToPhone(phone: phone, message: message)
        }
        completionHandler()
    }

    // Show notification even when app is in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
