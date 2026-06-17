import SwiftUI
import UserNotifications

@main
struct WatchTextWatchApp: App {
    init() {
        NotificationScheduler.shared.requestPermissionAndRegister()
        UNUserNotificationCenter.current().delegate = NotificationScheduler.shared
    }

    var body: some Scene {
        WindowGroup {
            AlarmSetView()
        }
    }
}
