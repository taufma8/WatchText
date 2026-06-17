import SwiftUI

struct AlarmSetView: View {
    @StateObject private var alarmStore = AlarmStore.shared
    @State private var alarmTime = Date().addingTimeInterval(3600)
    @State private var customMessage = ""
    @State private var isSet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("WatchText")
                    .font(.headline)

                DatePicker("", selection: $alarmTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()

                if alarmStore.contactName.isEmpty {
                    Text("Open iPhone app to add a contact first")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)
                } else {
                    Text("Notifying: \(alarmStore.contactName)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    TextField("Message (optional)", text: $customMessage)
                        .font(.caption)
                }

                Button(isSet ? "Alarm Set" : "Set Alarm") {
                    let message = customMessage.isEmpty ? alarmStore.defaultMessage : customMessage
                    NotificationScheduler.shared.schedule(
                        at: alarmTime,
                        phone: alarmStore.contactPhone,
                        message: message
                    )
                    isSet = true
                }
                .disabled(alarmStore.contactPhone.isEmpty)
                .buttonStyle(.borderedProminent)

                if isSet {
                    Text("Alarm set for \(alarmTime.formatted(date: .omitted, time: .shortened))")
                        .font(.caption2)
                        .foregroundStyle(.green)
                }
            }
            .padding()
        }
    }
}
