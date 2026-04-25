import SwiftUI

@main
struct SyphonSubApp: App {
    @StateObject private var receiverManager = ReceiverManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(receiverManager)
        }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About SyphonSub") {
                    showAboutPanel()
                }
            }
        }

        MenuBarExtra {
            MenuBarMenuView()
                .environmentObject(receiverManager)
        } label: {
            Image(systemName: receiverManager.isConnected ? "video.fill" : "video")
        }
        .menuBarExtraStyle(.menu)
    }
}

func showAboutPanel() {
    NSApp.activate(ignoringOtherApps: true)

    let centered = NSMutableParagraphStyle()
    centered.alignment = .center

    let credits = NSMutableAttributedString(
        string: "Copyright © 2026 Xylopyrographer\n\n",
        attributes: [.paragraphStyle: centered]
    )
    let repoURL = URL(string: "https://github.com/Xylopyrographer/SyphonSub")!
    credits.append(NSAttributedString(
        string: "github.com/Xylopyrographer/SyphonSub",
        attributes: [.link: repoURL, .paragraphStyle: centered]
    ))

    NSApplication.shared.orderFrontStandardAboutPanel(options: [
        .credits: credits
    ])
}
