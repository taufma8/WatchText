import Foundation

class ContactStore: ObservableObject {
    static let shared = ContactStore()

    @Published var contactName: String {
        didSet { UserDefaults.standard.set(contactName, forKey: "contactName") }
    }
    @Published var contactPhone: String {
        didSet { UserDefaults.standard.set(contactPhone, forKey: "contactPhone") }
    }
    @Published var defaultMessage: String {
        didSet { UserDefaults.standard.set(defaultMessage, forKey: "defaultMessage") }
    }

    private init() {
        contactName = UserDefaults.standard.string(forKey: "contactName") ?? ""
        contactPhone = UserDefaults.standard.string(forKey: "contactPhone") ?? ""
        defaultMessage = UserDefaults.standard.string(forKey: "defaultMessage") ?? "I'm awake!"
    }

    func save() {
        UserDefaults.standard.synchronize()
    }

    var asDictionary: [String: String] {
        ["contactName": contactName, "contactPhone": contactPhone, "defaultMessage": defaultMessage]
    }
}
