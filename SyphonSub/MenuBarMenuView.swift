import SwiftUI
import Syphon

struct MenuBarMenuView: View {
    @EnvironmentObject private var receiverManager: ReceiverManager

    var body: some View {
        if receiverManager.isConnected {
            Text("Receiving: \(selectedSourceLabel)")
        } else {
            Text("Not Connected")
        }

        Divider()

        Menu("Source: \(selectedSourceLabel)") {
            if receiverManager.servers.isEmpty {
                Text("No sources available")
            } else {
                ForEach(Array(receiverManager.servers.enumerated()), id: \.offset) { _, server in
                    Button(serverMenuName(server)) {
                        receiverManager.connect(to: server)
                    }
                }
            }
        }

        Divider()

        if receiverManager.isConnected {
            Button("Disconnect") {
                receiverManager.disconnect()
            }
        } else {
            Button("Connect") {
                if let server = receiverManager.selectedServer {
                    receiverManager.connect(to: server)
                }
            }
            .disabled(receiverManager.selectedUUID == nil)
        }

        Divider()

        Button("Show Window") {
            NSApp.activate(ignoringOtherApps: true)
        }

        Divider()

        Button("About SyphonSub") {
            showAboutPanel()
        }

        Button("Quit SyphonSub") {
            NSApplication.shared.terminate(nil)
        }
    }

    // MARK: - Helpers

    private var selectedSourceLabel: String {
        guard let server = receiverManager.selectedServer else { return "None" }
        return server[SyphonServerDescriptionAppNameKey] as? String ?? "Unknown"
    }

    private func serverMenuName(_ server: [String: Any]) -> String {
        let app = server[SyphonServerDescriptionAppNameKey] as? String ?? "Unknown"
        if let name = server[SyphonServerDescriptionNameKey] as? String, !name.isEmpty, name != app {
            return "\(app) — \(name)"
        }
        return app
    }
}
