import Foundation
import WatchConnectivity

class WatchSessionManager: NSObject, WCSessionDelegate {
    static let shared = WatchSessionManager()

    var onContactUpdate: ((String, String, String) -> Void)?

    private override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    func sendTriggerToPhone(phone: String, message: String) {
        let payload: [String: Any] = ["action": "sendMessage", "phone": phone, "text": message]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: nil)
        } else {
            // Queue for delivery when iPhone becomes reachable
            WCSession.default.transferUserInfo(payload)
        }
    }

    // Receives contact info synced from iPhone app
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        let name = userInfo["contactName"] as? String ?? ""
        let phone = userInfo["contactPhone"] as? String ?? ""
        let message = userInfo["defaultMessage"] as? String ?? ""
        onContactUpdate?(name, phone, message)
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
}
