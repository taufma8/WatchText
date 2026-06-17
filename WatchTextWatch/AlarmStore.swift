import Foundation

class AlarmStore: ObservableObject {
    static let shared = AlarmStore()

    @Published var contactName: String = ""
    @Published var contactPhone: String = ""
    @Published var defaultMessage: String = "I'm awake!"

    private init() {
        contactName = UserDefaults.standard.string(forKey: "contactName") ?? ""
        contactPhone = UserDefaults.standard.string(forKey: "contactPhone") ?? ""
        defaultMessage = UserDefaults.standard.string(forKey: "defaultMessage") ?? "I'm awake!"

        WatchSessionManager.shared.onContactUpdate = { [weak self] name, phone, message in
            DispatchQueue.main.async {
                self?.contactName = name
                self?.contactPhone = phone
                self?.defaultMessage = message
                UserDefaults.standard.set(name, forKey: "contactName")
                UserDefaults.standard.set(phone, forKey: "contactPhone")
                UserDefaults.standard.set(message, forKey: "defaultMessage")
            }
        }
    }
}
