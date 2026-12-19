import Cocoa

/// A floating panel that does not activate the app. A repeat replaces the text and restarts the timer.
final class FlowClipboardNotice {
    static let shared = FlowClipboardNotice()

    private var panel: NSPanel?
    private var label: NSTextField?
    private var hideWork: DispatchWorkItem?

    private init() {}

    func show(text: String) {
        let panel = ensurePanel()
        label?.stringValue = text
        place(panel)
        panel.orderFrontRegardless()
        NSSound.beep()
        hideWork?.cancel()
        let work = DispatchWorkItem { [weak panel] in
            panel?.orderOut(nil)
        }
        hideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: work)
    }

    private func ensurePanel() -> NSPanel {
        if let panel {
            return panel
        }
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 72),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true

        let background = NSView(frame: panel.contentView?.bounds ?? .zero)
        background.wantsLayer = true
        background.layer?.backgroundColor = NSColor(white: 0.12, alpha: 0.94).cgColor
        background.layer?.cornerRadius = 12
        background.autoresizingMask = [.width, .height]
        panel.contentView?.addSubview(background)

        let label = NSTextField(frame: NSRect(x: 16, y: 12, width: 328, height: 48))
        label.isEditable = false
        label.isSelectable = false
        label.isBezeled = false
        label.drawsBackground = false
        label.textColor = .white
        label.font = .systemFont(ofSize: 13)
        label.lineBreakMode = .byWordWrapping
        label.maximumNumberOfLines = 3
        label.cell?.wraps = true
        label.cell?.isScrollable = false
        label.autoresizingMask = [.width, .height]
        background.addSubview(label)

        self.label = label
        self.panel = panel
        return panel
    }

    private func place(_ panel: NSPanel) {
        guard let visible = NSScreen.main?.visibleFrame else { return }
        let size = panel.frame.size
        panel.setFrameOrigin(NSPoint(x: visible.maxX - size.width - 16, y: visible.minY + 16))
    }
}
