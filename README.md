# SyphonSub

A lightweight native macOS utility that subscribes to any [Syphon](https://syphon.info) video stream and displays it in a window.

Use it to receive a real-time video feed from [SyphonPub](https://github.com/Xylopyrographer/SyphonPub), OBS, ProPresenter, Resolume, VDMX, or any other Syphon-compatible application.

SyphonSub is a modern, open-source implementation built from scratch using current Apple frameworks.

---

## Requirements

- macOS 14.6 (Sonoma) or later

---

## Installation

Download the latest release from the [GitHub Releases](https://github.com/Xylopyrographer/SyphonSub/releases) page.

### First Launch — Gatekeeper

macOS will block unsigned apps on first launch. To open SyphonSub:

1. In Finder, right-click (or Control-click) `SyphonSub.app` and choose **Open**.
2. A dialog will appear warning that the app is from an unidentified developer. Click **Open**.

You only need to do this once. After the first launch, macOS will remember your choice.

---

## Build from Source

1. Clone the repository, including the Syphon Framework submodule:

   ```
   git clone --recurse-submodules https://github.com/Xylopyrographer/SyphonSub.git
   ```

2. Open `SyphonSub.xcodeproj` in Xcode.

3. Build and run with **Product > Run** (or `Cmd+R`).

4. The project was built using Xcode 26.4.1.

---

## Usage

1. **Launch SyphonSub** — the source list on the left populates automatically as Syphon servers appear on the local machine. No refresh is needed; the list stays current.
2. **Select a source** — click any server in the list to connect. The stream appears in the preview pane on the right.
3. **Switch sources** — click any other row to switch to it immediately.
4. **Disconnect** — click **Disconnect** in the main window header to stop the stream without quitting. Click any source row to reconnect.

The menu bar icon mirrors all controls, so the main window does not need to stay open once a source is connected.

---

## Release Notes

### 1.0

- Initial release.
- Subscribes to any Syphon source on the local machine.
- Displays the stream in a resizable window.
- Menu bar icon with source selection and connection controls.

---

## License

SyphonSub is released under the [MIT License](LICENSE).

It incorporates the [Syphon Framework](https://github.com/Syphon/Syphon-Framework), which is distributed under the BSD 2-Clause License. See [LICENSE](LICENSE) for full details.
