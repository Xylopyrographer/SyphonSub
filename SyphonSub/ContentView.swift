import SwiftUI
import Syphon

struct ContentView: View {
    @EnvironmentObject private var receiverManager: ReceiverManager

    var body: some View {
        HSplitView {
            serverListPane
            displayPane
        }
        .frame(minWidth: 640, minHeight: 400)
    }

    // MARK: - Server list

    private var serverListPane: some View {
        VStack(spacing: 0) {
            HStack {
                Text("SyphonSub")
                    .font(.headline)
                Spacer()
                if receiverManager.isConnected {
                    Button("Disconnect") {
                        receiverManager.disconnect()
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.bar)

            Divider()

            if receiverManager.servers.isEmpty {
                ContentUnavailableView(
                    "No Sources Found",
                    systemImage: "tv.slash",
                    description: Text("No Syphon servers are running. Start SyphonPub, OBS, Resolume, or another Syphon-compatible app.")
                )
            } else {
                serverList
            }
        }
        .frame(minWidth: 200, idealWidth: 240, maxWidth: 300)
    }

    private var serverList: some View {
        List {
            ForEach(receiverManager.servers.indices, id: \.self) { index in
                let server = receiverManager.servers[index]
                let uuid = server[SyphonServerDescriptionUUIDKey] as? String
                ServerRow(server: server, isSelected: uuid == receiverManager.selectedUUID)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        receiverManager.connect(to: server)
                    }
            }
        }
        .listStyle(.plain)
    }

    // MARK: - Display pane

    private var displayPane: some View {
        ZStack {
            Color.black

            if receiverManager.isConnected {
                MetalView(receiverManager: receiverManager)
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "video.slash")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text(receiverManager.selectedUUID == nil
                         ? "Select a source from the list"
                         : "Connecting…")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(minWidth: 320, minHeight: 240)
    }
}

// MARK: - Server Row

struct ServerRow: View {
    let server: [String: Any]
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(server[SyphonServerDescriptionAppNameKey] as? String ?? "Unknown App")
                .font(.subheadline)
                .fontWeight(.medium)
            if let name = server[SyphonServerDescriptionNameKey] as? String, !name.isEmpty {
                Text(name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
        .listRowBackground(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
    }
}

#Preview {
    ContentView()
}
