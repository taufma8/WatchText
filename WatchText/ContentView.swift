import SwiftUI
import MessageUI

struct ContentView: View {
    @StateObject private var contactStore = ContactStore.shared
    @EnvironmentObject private var sessionManager: WatchSessionManager
    @State private var showingMessage = false
    @State private var syncStatus = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Who to notify when your alarm fires") {
                    TextField("Contact name", text: $contactStore.contactName)
                    TextField("Phone number", text: $contactStore.contactPhone)
                        .keyboardType(.phonePad)
                }

                Section("Default message") {
                    TextField("e.g. I'm awake!", text: $contactStore.defaultMessage, axis: .vertical)
                        .lineLimit(3...5)
                }

                Section {
                    Button("Save & Sync to Watch") {
                        contactStore.save()
                        sessionManager.syncContactToWatch()
                        syncStatus = "Synced to Watch"
                    }
                    .frame(maxWidth: .infinity)

                    if !syncStatus.isEmpty {
                        Text(syncStatus)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Pending sends") {
                    if sessionManager.pendingPhone.isEmpty {
                        Text("No pending messages")
                            .foregroundStyle(.secondary)
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ready to send to \(sessionManager.pendingPhone)")
                            Text("\"\(sessionManager.pendingMessage)\"")
                                .foregroundStyle(.secondary)
                        }

                        Button("Send Now") {
                            showingMessage = true
                        }
                        .foregroundStyle(.blue)
                    }
                }
            }
            .navigationTitle("WatchText")
            .sheet(isPresented: $showingMessage, onDismiss: {
                sessionManager.clearPending()
            }) {
                MessageComposeView(
                    recipients: [sessionManager.pendingPhone],
                    body: sessionManager.pendingMessage,
                    isPresented: $showingMessage
                )
            }
            .onReceive(sessionManager.$pendingPhone) { phone in
                if !phone.isEmpty {
                    showingMessage = true
                }
            }
        }
    }
}
