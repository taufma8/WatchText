import Foundation
import WatchConnectivity

class WatchSessionManager: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchSessionManager()

    @Published var pendingPhone = ""
    @Published var pendingMessage = ""

    private override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    func syncContactToWatch() {
        WCSession.default.transferUserInfo(ContactStore.shared.asDictionary)
    }

    func clearPending() {
        pendingPhone = ""
        pendingMessage = ""
    }

    // Receives "send message" trigger from Watch
    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard message["action"] as? String == "sendMessage",
              let phone = message["phone"] as? String,
              let text = message["text"] as? String else { return }
        DispatchQueue.main.async {
            self.pendingPhone = phone
            self.pendingMessage = text
        }
    }

    // Receives trigger when app is in background
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        guard userInfo["action"] as? String == "sendMessage",
              let phone = userInfo["phone"] as? String,
              let text = userInfo["text"] as? String else { return }
        DispatchQueue.main.async {
            self.pendingPhone = phone
            self.pendingMessage = text
        }
    }

    // Required WCSessionDelegate stubs for iOS
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { WCSession.default.activate() }
}
