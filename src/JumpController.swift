import Cocoa

final class TimecodeEntryField: NSTextField {
    private var allowsEditingFocus = false
    var dragMovesWindow = false

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override var acceptsFirstResponder: Bool { allowsEditingFocus }

    override func becomeFirstResponder() -> Bool {
        guard allowsEditingFocus else { return false }
        return super.becomeFirstResponder()
    }

    override func mouseDown(with event: NSEvent) {
        if dragMovesWindow && currentEditor() == nil, let window {
            let origin = window.frame.origin
            let start = window.convertPoint(toScreen: event.locationInWindow)
            var dragged = false
            while let next = window.nextEvent(matching: [.leftMouseDragged, .leftMouseUp]) {
                let mouse = NSEvent.mouseLocation
                let dx = mouse.x - start.x
                let dy = mouse.y - start.y
                if next.type == .leftMouseDragged && (dragged || hypot(dx, dy) >= 4) {
                    dragged = true
                    window.setFrameOrigin(NSPoint(x: origin.x + dx, y: origin.y + dy))
                }
                if next.type == .leftMouseUp {
                    if !dragged && next.timestamp - event.timestamp <= 0.3 {
                        allowsEditingFocus = true
                        stringValue = ""
                        window.makeFirstResponder(self)
                        selectText(nil)
                        currentEditor()?.string = ""
                        (currentEditor() as? NSTextView)?.setSelectedRange(NSRange(location: 0, length: 0))
                    }
                    break
                }
            }
            return
        }
        let starting = currentEditor() == nil
        allowsEditingFocus = true
        if starting { stringValue = "" }
        super.mouseDown(with: event)
        if starting {
            currentEditor()?.string = ""
            (currentEditor() as? NSTextView)?.setSelectedRange(NSRange(location: 0, length: 0))
        }
    }

    override func textDidEndEditing(_ notification: Notification) {
        allowsEditingFocus = false
        super.textDidEndEditing(notification)
    }
}

final class JumpCloseButton: NSButton {
    override func draw(_ dirtyRect: NSRect) {
        NSColor(calibratedWhite: isHighlighted ? 0.85 : 0.55, alpha: 1).setStroke()
        let cross = NSBezierPath()
        cross.lineWidth = 1.4
        cross.lineCapStyle = .round
        let cx = bounds.midX
        let cy = bounds.midY
        cross.move(to: NSPoint(x: cx - 3.5, y: cy - 3.5))
        cross.line(to: NSPoint(x: cx + 3.5, y: cy + 3.5))
        cross.move(to: NSPoint(x: cx - 3.5, y: cy + 3.5))
        cross.line(to: NSPoint(x: cx + 3.5, y: cy - 3.5))
        cross.stroke()
    }
}

final class JumpController: NSObject, NSTextFieldDelegate, NSWindowDelegate {
    private weak var mainField: NSTextField?
    private weak var mainWindow: NSWindow?
    private var detachedField: NSTextField?
    private var detachedPanel: TimecodePanel?
    private var latest = "--:--:--:--"
    private var request: Process?
    private var requestID = UUID()
    var onDetach: ((Bool) -> Void)?

    func configure(_ field: NSTextField, window: NSWindow) {
        mainField = field
        mainWindow = window
        prepare(field)
    }

    private func prepare(_ field: NSTextField) {
        field.focusRingType = .none
        field.isEditable = true
        field.isSelectable = true
        field.isBezeled = false
        field.drawsBackground = false
        field.delegate = self
        field.toolTip = "Short click to enter or paste a timecode. In the separate window, drag the readout to move it. Return jumps; Esc cancels."
    }

    func update(_ value: String) {
        latest = value
        for field in [mainField, detachedField].compactMap({ $0 }) {
            if field.currentEditor() == nil { field.stringValue = value }
        }
    }

    func controlTextDidEndEditing(_ notification: Notification) { update(latest) }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        if selector == #selector(NSResponder.insertNewline(_:)) {
            let text = textView.string.trimmingCharacters(in: .whitespacesAndNewlines)
            control.window?.makeFirstResponder(nil)
            jump(text)
            return true
        }
        if selector == #selector(NSResponder.cancelOperation(_:)) {
            control.window?.makeFirstResponder(nil)
            update(latest)
            return true
        }
        return false
    }

    func showDetached() {
        if let detachedPanel {
            detachedPanel.orderFrontRegardless()
            return
        }
        let panel = TimecodePanel(contentRect: NSRect(x: 200, y: 300, width: 360, height: 48),
                                  styleMask: [.borderless, .resizable, .nonactivatingPanel],
                                  backing: .buffered, defer: false)
        panel.title = "Master TC — Jump To"
        panel.isMovableByWindowBackground = true
        panel.hasShadow = true
        panel.contentView?.wantsLayer = true
        panel.contentView?.layer?.cornerRadius = 7
        panel.contentView?.layer?.masksToBounds = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.minSize = NSSize(width: 240, height: 32)
        panel.contentAspectRatio = NSSize(width: 7.5, height: 1)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.contentView?.layer?.backgroundColor = NSColor.black.cgColor
        let field = TimecodeEntryField(labelWithString: latest)
        field.dragMovesWindow = true
        prepare(field)
        field.textColor = mainField?.textColor ?? .systemGreen
        field.font = NSFont.monospacedSystemFont(ofSize: 38, weight: .medium)
        field.alignment = .center
        field.translatesAutoresizingMaskIntoConstraints = false
        panel.contentView!.addSubview(field)
        NSLayoutConstraint.activate([
            field.centerYAnchor.constraint(equalTo: panel.contentView!.centerYAnchor),
            field.leadingAnchor.constraint(equalTo: panel.contentView!.leadingAnchor, constant: 6),
            field.trailingAnchor.constraint(equalTo: panel.contentView!.trailingAnchor, constant: -22)
        ])
        let close = JumpCloseButton(title: "", target: self, action: #selector(closeDetached))
        close.setAccessibilityLabel("Return Master TC to main window")
        close.bezelStyle = .inline
        close.isBordered = false
        close.contentTintColor = .secondaryLabelColor
        close.toolTip = "Return Master TC to main window"
        close.translatesAutoresizingMaskIntoConstraints = false
        panel.contentView!.addSubview(close)
        NSLayoutConstraint.activate([
            close.topAnchor.constraint(equalTo: panel.contentView!.topAnchor, constant: 1),
            close.trailingAnchor.constraint(equalTo: panel.contentView!.trailingAnchor, constant: -1),
            close.widthAnchor.constraint(equalToConstant: 18),
            close.heightAnchor.constraint(equalToConstant: 18)
        ])
        detachedField = field
        detachedPanel = panel
        panel.editableMaster = field
        let restored = panel.setFrameUsingName("DetachedMasterTCCompact")
        if !restored, let old = UserDefaults.standard.string(forKey: "NSWindow Frame DetachedMasterTC") {
            let parts = old.split(separator: " ").compactMap { Double($0) }
            if parts.count >= 4 {
                let width = max(240, CGFloat(parts[2]))
                panel.setFrame(NSRect(x: parts[0], y: parts[1] + parts[3] - Double(width / 7.5),
                                      width: width, height: width / 7.5), display: false)
            }
        }
        if !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(panel.frame) }) { panel.center() }
        panel.setFrameAutosaveName("DetachedMasterTCCompact")
        panel.delegate = self
        onDetach?(true)
        resizeDetached()
        panel.initialFirstResponder = nil
        panel.orderFrontRegardless()
    }

    @objc private func closeDetached() { detachedPanel?.close() }

    func windowWillClose(_ notification: Notification) {
        onDetach?(false)
        detachedField = nil
        detachedPanel = nil
    }

    func windowDidResize(_ notification: Notification) { resizeDetached() }

    private func resizeDetached() {
        guard let panel = detachedPanel, let field = detachedField else { return }
        let reference = NSFont.monospacedSystemFont(ofSize: 100, weight: .medium)
        let textWidth = ("00:00:00:00*" as NSString).size(withAttributes: [.font: reference]).width
        let size = max(12, min(100 * (panel.contentView!.bounds.width - 30) / textWidth,
                               100 * (panel.contentView!.bounds.height - 8) / reference.capHeight))

        field.font = NSFont.monospacedSystemFont(ofSize: size, weight: .medium)
    }

    private func showError(_ text: String) {
        let alert = NSAlert()
        alert.messageText = "Could not jump to timecode"
        alert.informativeText = text
        alert.runModal()
    }

    private func jump(_ text: String) {
        guard request == nil else {
            showError("A jump is still pending. Stop playback and wait for it to finish.")
            return
        }
        let candidates = ["/Applications/DaVinci Resolve/DaVinci Resolve.app/Contents/Applications/ResolvePython",
                          "/opt/homebrew/bin/python3", "/usr/local/bin/python3", "/usr/bin/python3"]
        guard let python = candidates.first(where: { FileManager.default.isExecutableFile(atPath: $0) }),
              let script = Bundle.main.resourceURL?.appendingPathComponent("bridge.py") else {
            showError("No compatible Python interpreter was found.")
            return
        }
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: python)
        process.arguments = ["-u", script.path, "--jump", text]
        var environment = ProcessInfo.processInfo.environment
        let mode = UserDefaults.standard.integer(forKey: "DisplayMode")
        environment["TIMECODE_DISPLAY_MODE"] = ["auto", "50i", "progressive"][min(2, max(0, mode))]
        process.environment = environment
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        let identifier = UUID()
        requestID = identifier
        request = process
        process.terminationHandler = { [weak self] _ in
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let result = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            DispatchQueue.main.async {
                guard let self, self.requestID == identifier else { return }
                self.request = nil
                if result?["ok"] as? Bool != true {
                    self.showError(result?["error"] as? String ?? "The connection ended without confirming the jump.")
                }
            }
        }
        do { try process.run() } catch {
            request = nil
            showError(error.localizedDescription)
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            guard let self, self.requestID == identifier, process.isRunning else { return }
            self.requestID = UUID()
            process.terminate()
            self.request = nil
            self.showError("Resolve did not confirm the jump in time. Stop playback and verify the playhead before trying again.")
        }
    }

    func stop() {
        requestID = UUID()
        if request?.isRunning == true { request?.terminate() }
        request = nil
    }
}
