import Foundation
import Combine
import Metal
import Syphon

@MainActor
final class ReceiverManager: NSObject, ObservableObject {

    // MARK: - Published state

    @Published var servers: [[String: Any]] = []
    @Published var selectedUUID: String? = nil
    @Published var isConnected = false

    // MARK: - Metal

    let metalDevice: MTLDevice

    // Accessed from the MTKView draw loop (background thread).
    // SyphonMetalClient is internally thread-safe; stop() is called before nil assignment.
    nonisolated(unsafe) private(set) var syphonClient: SyphonMetalClient?

    // MARK: - Private

    private var observers: [NSObjectProtocol] = []

    // MARK: - Init

    override init() {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("Metal is not available on this device")
        }
        metalDevice = device
        super.init()
        setupDirectoryObservers()
        refreshServers()
    }

    deinit {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    // MARK: - Server list

    var selectedServer: [String: Any]? {
        guard let uuid = selectedUUID else { return nil }
        return servers.first { ($0[SyphonServerDescriptionUUIDKey] as? String) == uuid }
    }

    func refreshServers() {
        servers = SyphonServerDirectory.shared().servers.map { $0 as [String: Any] }

        // If the active client went invalid (server retired), clean up.
        if let client = syphonClient, !client.isValid {
            disconnect()
            return
        }

        // If the selected UUID is no longer in the server list, clear it.
        if let uuid = selectedUUID,
           !servers.contains(where: { ($0[SyphonServerDescriptionUUIDKey] as? String) == uuid }) {
            disconnect()
        }
    }

    // MARK: - Connection

    func connect(to server: [String: Any]) {
        syphonClient?.stop()
        let client = SyphonMetalClient(
            serverDescription: server,
            device: metalDevice,
            options: nil,
            newFrameHandler: nil
        )
        syphonClient = client
        selectedUUID = server[SyphonServerDescriptionUUIDKey] as? String
        isConnected = client.isValid
    }

    func disconnect() {
        syphonClient?.stop()
        syphonClient = nil
        isConnected = false
        selectedUUID = nil
    }

    // MARK: - Private

    private func setupDirectoryObservers() {
        let names: [NSNotification.Name] = [
            .SyphonServerAnnounce,
            .SyphonServerUpdate,
            .SyphonServerRetire,
        ]
        observers = names.map { name in
            NotificationCenter.default.addObserver(
                forName: name,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in self?.refreshServers() }
            }
        }
    }
}
