import Cocoa

// MARK: - Raster-Presets

enum GridPreset: Int, CaseIterable {
    case fine = 0
    case medium = 1
    case coarse = 2

    var spacing: CGFloat {
        switch self {
        case .fine:   return 25
        case .medium: return 50
        case .coarse: return 100
        }
    }

    var alpha: CGFloat {
        switch self {
        case .fine:   return 0.08
        case .medium: return 0.15
        case .coarse: return 0.25
        }
    }

    var title: String {
        switch self {
        case .fine:   return "Fein – 25 px"
        case .medium: return "Mittel – 50 px"
        case .coarse: return "Grob – 100 px"
        }
    }
}

// MARK: - View, die das Gitter zeichnet

final class GridView: NSView {
    var preset: GridPreset = .medium {
        didSet { needsDisplay = true }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        let spacing = preset.spacing
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(preset.alpha).cgColor)
        ctx.setLineWidth(1)
        ctx.beginPath()

        let w = bounds.width
        let h = bounds.height

        var x: CGFloat = 0.5
        while x <= w {
            ctx.move(to: CGPoint(x: x, y: 0))
            ctx.addLine(to: CGPoint(x: x, y: h))
            x += spacing
        }

        var y: CGFloat = 0.5
        while y <= h {
            ctx.move(to: CGPoint(x: 0, y: y))
            ctx.addLine(to: CGPoint(x: w, y: y))
            y += spacing
        }

        ctx.strokePath()
    }
}

// MARK: - Klick-durchlässiges Overlay-Fenster

final class OverlayWindow: NSWindow {
    init(screen: NSScreen) {
        super.init(contentRect: screen.frame,
                   styleMask: .borderless,
                   backing: .buffered,
                   defer: false)

        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true            // <- alle Klicks/Scrolls gehen an das Fenster dahinter
        level = .screenSaver                  // <- über allen normalen Programmen
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        isReleasedWhenClosed = false

        let view = GridView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.autoresizingMask = [.width, .height]
        contentView = view

        setFrame(screen.frame, display: true)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

// MARK: - App-Delegate: Menüleisten-Icon + Steuerung

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var windows: [OverlayWindow] = []
    private let defaults = UserDefaults.standard

    private var enabled: Bool {
        get { defaults.object(forKey: "enabled") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "enabled"); apply() }
    }

    private var preset: GridPreset {
        get { GridPreset(rawValue: defaults.integer(forKey: "preset")) ?? .medium }
        set { defaults.set(newValue.rawValue, forKey: "preset"); apply() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let img = NSImage(systemSymbolName: "squareshape.split.3x3",
                                 accessibilityDescription: "Grid Overlay") {
                img.isTemplate = true
                button.image = img
            } else {
                button.title = "#"
            }
        }

        rebuildWindows()
        apply()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil)
    }

    @objc private func screensChanged() {
        rebuildWindows()
        apply()
    }

    private func rebuildWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows = NSScreen.screens.map { OverlayWindow(screen: $0) }
    }

    private func apply() {
        for w in windows {
            (w.contentView as? GridView)?.preset = preset
            if enabled {
                w.orderFrontRegardless()
            } else {
                w.orderOut(nil)
            }
        }
        buildMenu()
    }

    private func buildMenu() {
        let menu = NSMenu()

        let toggle = NSMenuItem(title: "Raster anzeigen",
                                action: #selector(toggleEnabled),
                                keyEquivalent: "")
        toggle.target = self
        toggle.state = enabled ? .on : .off
        menu.addItem(toggle)

        menu.addItem(.separator())

        for p in GridPreset.allCases {
            let item = NSMenuItem(title: p.title,
                                  action: #selector(selectPreset(_:)),
                                  keyEquivalent: "")
            item.target = self
            item.tag = p.rawValue
            item.state = (p == preset) ? .on : .off
            menu.addItem(item)
        }

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Beenden",
                                action: #selector(NSApplication.terminate(_:)),
                                keyEquivalent: "q"))

        statusItem.menu = menu
    }

    @objc private func toggleEnabled() {
        enabled.toggle()
    }

    @objc private func selectPreset(_ sender: NSMenuItem) {
        guard let p = GridPreset(rawValue: sender.tag) else { return }
        preset = p
    }
}

// MARK: - Einstiegspunkt

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)   // kein Dock-Icon
app.run()
