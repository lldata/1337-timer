// Deep Fitness Timer: a transparent stopwatch with laps that floats above every
// app, full-screen spaces included. Built with build.sh (swiftc, no Xcode project).
import AppKit
import Carbon.HIToolbox

// MARK: - Stopwatch

final class Stopwatch {
    private(set) var running = false
    private var startAt = Date()
    private var acc: TimeInterval = 0
    private(set) var lapAt: TimeInterval = 0
    private(set) var laps: [TimeInterval] = []
    private let d = UserDefaults.standard

    var elapsed: TimeInterval { acc + (running ? Date().timeIntervalSince(startAt) : 0) }
    var current: TimeInterval { elapsed - lapAt }

    init() {
        running = d.bool(forKey: "running")
        startAt = Date(timeIntervalSince1970: d.double(forKey: "startAt"))
        acc = d.double(forKey: "acc")
        lapAt = d.double(forKey: "lapAt")
        laps = (d.array(forKey: "laps") as? [Double]) ?? []
    }

    private func save() {
        d.set(running, forKey: "running")
        d.set(startAt.timeIntervalSince1970, forKey: "startAt")
        d.set(acc, forKey: "acc")
        d.set(lapAt, forKey: "lapAt")
        d.set(laps, forKey: "laps")
    }

    private func start() { if !running { startAt = Date(); running = true } }

    func toggle() {
        if running { acc = elapsed; running = false } else { start() }
        save()
    }

    /// Records the running lap (if at least a second long) and starts the next one.
    func lap() {
        let e = elapsed
        if e - lapAt >= 1 { laps.append(e - lapAt); lapAt = e }
        start()
        save()
    }

    func reset() {
        running = false; acc = 0; lapAt = 0; laps = []
        save()
    }
}

func fmt(_ t: TimeInterval) -> String {
    let s = max(0, Int(t)), h = s / 3600, m = s / 60 % 60, r = s % 60
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, r) : String(format: "%d:%02d", m, r)
}

// MARK: - Global hot keys (Carbon: works without Accessibility permission)

var hotKeyHandlers: [UInt32: () -> Void] = [:]

func installHotKeyHandler() {
    var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
        var hk = EventHotKeyID()
        GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                          nil, MemoryLayout<EventHotKeyID>.size, nil, &hk)
        let id = hk.id
        DispatchQueue.main.async { hotKeyHandlers[id]?() }
        return noErr
    }, 1, &spec, nil, nil)
}

@discardableResult
func registerHotKey(id: UInt32, keyCode: Int, mods: Int, _ f: @escaping () -> Void) -> Bool {
    var ref: EventHotKeyRef?
    let hkID = EventHotKeyID(signature: OSType(0x4446_5452), id: id) // 'DFTR'
    let st = RegisterEventHotKey(UInt32(keyCode), UInt32(mods), hkID, GetApplicationEventTarget(), 0, &ref)
    if st == noErr { hotKeyHandlers[id] = f }
    return st == noErr
}

let hyper = cmdKey | controlKey | optionKey | shiftKey

// MARK: - Window

final class Panel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// A label that lets clicks fall through to the view behind it (so dragging works anywhere).
final class PassLabel: NSTextField {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

/// The red close light of a macOS window: a dot that shows its × while the pointer is on it.
final class CloseLight: NSButton {
    private var over = false { didSet { needsDisplay = true } }
    override func updateTrackingAreas() {
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }
    override func mouseEntered(with event: NSEvent) { over = true }
    override func mouseExited(with event: NSEvent) { over = false }
    override func draw(_ dirtyRect: NSRect) {
        let r = bounds.insetBy(dx: 0.5, dy: 0.5)
        NSColor(red: 1, green: 0.373, blue: 0.341, alpha: 1).setFill()
        NSBezierPath(ovalIn: r).fill()
        NSColor(red: 0.886, green: 0.271, blue: 0.247, alpha: 1).setStroke()
        NSBezierPath(ovalIn: r).stroke()
        guard over else { return }
        let x = NSBezierPath(), c = NSPoint(x: bounds.midX, y: bounds.midY), d = bounds.width * 0.2
        x.move(to: NSPoint(x: c.x - d, y: c.y - d)); x.line(to: NSPoint(x: c.x + d, y: c.y + d))
        x.move(to: NSPoint(x: c.x - d, y: c.y + d)); x.line(to: NSPoint(x: c.x + d, y: c.y - d))
        x.lineWidth = 1.3
        x.lineCapStyle = .round
        NSColor(red: 0.30, green: 0.0, blue: 0.0, alpha: 0.8).setStroke()
        x.stroke()
    }
}

final class TimerView: NSView {
    let watch: Stopwatch
    var onChange: () -> Void = {}
    private let time = PassLabel(labelWithString: "0:00")
    private let sub = PassLabel(labelWithString: "")
    private let dot = NSView()
    private let row = NSStackView()
    private let goButton = NSButton(title: "Start", target: nil, action: nil)
    private let close = CloseLight(title: "", target: nil, action: nil)
    private var hovered = false { didSet { needsDisplay = true; applyHover() } }

    init(watch: Stopwatch) {
        self.watch = watch
        super.init(frame: .zero)
        wantsLayer = true
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.9)
        shadow.shadowBlurRadius = 4
        shadow.shadowOffset = .zero
        for l in [time, sub] {
            l.textColor = .white
            l.alignment = .center
            l.shadow = shadow
            l.lineBreakMode = .byClipping
            addSubview(l)
        }
        dot.wantsLayer = true
        dot.layer?.backgroundColor = NSColor(red: 0.9, green: 0.28, blue: 0.18, alpha: 1).cgColor
        dot.layer?.cornerRadius = 4
        dot.layer?.borderColor = NSColor.white.cgColor
        dot.layer?.borderWidth = 1
        addSubview(dot)
        close.isBordered = false
        close.target = self
        close.action = #selector(hide)
        close.toolTip = "Luk (vis igen fra stopuret i menulinjen)"
        addSubview(close)

        func button(_ title: String, _ action: Selector, tip: String? = nil) -> NSButton {
            let b = NSButton(title: title, target: self, action: action)
            b.bezelStyle = .rounded
            b.controlSize = .small
            b.font = .systemFont(ofSize: 11, weight: .semibold)
            b.toolTip = tip
            return b
        }
        let lapButton = button("Omgang", #selector(lap), tip: "Mellemrum, eller Hyper+Mellemrum overalt")
        lapButton.bezelColor = NSColor(red: 0.9, green: 0.28, blue: 0.18, alpha: 1)
        goButton.target = self; goButton.action = #selector(toggle)
        goButton.bezelStyle = .rounded; goButton.controlSize = .small
        goButton.font = .systemFont(ofSize: 11, weight: .semibold)
        goButton.toolTip = "P, eller Hyper+P overalt"
        row.orientation = .horizontal
        row.spacing = 4
        for b in [lapButton, goButton, button("Nulstil", #selector(reset), tip: "R, eller Hyper+R overalt"),
                  button("−", #selector(smaller), tip: "Mindre"), button("+", #selector(bigger), tip: "Større")] {
            row.addArrangedSubview(b)
        }
        addSubview(row)
        applyHover()
    }
    required init?(coder: NSCoder) { fatalError() }

    override var acceptsFirstResponder: Bool { true }
    override var isFlipped: Bool { true }

    override func updateTrackingAreas() {
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }
    override func mouseEntered(with event: NSEvent) { hovered = true }
    override func mouseExited(with event: NSEvent) { hovered = false }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        window?.performDrag(with: event)
    }

    override func keyDown(with event: NSEvent) {
        if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty { return super.keyDown(with: event) }
        switch event.charactersIgnoringModifiers?.lowercased() {
        case " ": if !event.isARepeat { lap() }
        case "p": toggle()
        case "r": reset()
        default: super.keyDown(with: event)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        // Nearly invisible when idle: a fully transparent pixel would let clicks and hover fall through.
        NSColor.black.withAlphaComponent(hovered ? 0.55 : 0.006).setFill()
        NSBezierPath(roundedRect: bounds, xRadius: 14, yRadius: 14).fill()
    }

    override func layout() {
        super.layout()
        let w = bounds.width, h = bounds.height
        let rowH: CGFloat = 26
        let showSub = h >= 110
        let timeSize = max(20, min(h * (showSub ? 0.46 : 0.62), w * 0.27))
        time.font = .monospacedDigitSystemFont(ofSize: timeSize, weight: .heavy)
        sub.font = .monospacedDigitSystemFont(ofSize: max(11, min(timeSize * 0.2, 18)), weight: .bold)
        sub.isHidden = !showSub
        let tH = time.intrinsicContentSize.height, sH = showSub ? sub.intrinsicContentSize.height : 0
        let block = tH + sH
        let top = max(4, (h - block) / 2 - (hovered ? rowH / 2 : 0))
        time.frame = NSRect(x: 0, y: top, width: w, height: tH)
        sub.frame = NSRect(x: 0, y: top + tH, width: w, height: sH)
        let rw = row.fittingSize.width
        row.frame = NSRect(x: (w - rw) / 2, y: h - rowH - 4, width: rw, height: rowH)
        dot.frame = NSRect(x: 8, y: 8, width: 8, height: 8)
        close.frame = NSRect(x: 9, y: 9, width: 12, height: 12)
    }

    private func applyHover() {
        row.isHidden = !hovered
        close.isHidden = !hovered
        needsLayout = true
        refresh()
    }

    func refresh() {
        time.stringValue = fmt(watch.current)
        let n = watch.laps.count
        var s = n > 0 ? "Omgang \(n + 1) · forrige \(fmt(watch.laps[n - 1])) · " : ""
        s += "I alt \(fmt(watch.elapsed))"
        if !watch.running && watch.elapsed > 0 { s = "Pause · " + s }
        sub.stringValue = s
        goButton.title = watch.running ? "Pause" : (watch.elapsed > 0 ? "Fortsæt" : "Start")
        dot.isHidden = !watch.running || hovered
    }

    @objc func lap() { watch.lap(); refresh(); onChange() }
    @objc func toggle() { watch.toggle(); refresh(); onChange() }
    @objc func reset() { watch.reset(); refresh(); onChange() }
    @objc func hide() { window?.orderOut(nil) }
    @objc func smaller() { scale(0.85) }
    @objc func bigger() { scale(1.18) }

    private func scale(_ f: CGFloat) {
        guard let win = window else { return }
        var r = win.frame
        let top = r.maxY
        r.size.width = max(win.minSize.width, r.width * f)
        r.size.height = max(win.minSize.height, r.height * f)
        r.origin.y = top - r.height
        win.setFrame(r, display: true, animate: false)
    }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    let watch = Stopwatch()
    var panel: Panel!
    var view: TimerView!
    var status: NSStatusItem!
    var shortcutInfo = ""

    func applicationDidFinishLaunching(_ note: Notification) {
        panel = Panel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 150),
                      styleMask: [.borderless, .nonactivatingPanel, .resizable],
                      backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = false
        panel.minSize = NSSize(width: 140, height: 70)
        view = TimerView(watch: watch)
        view.onChange = { [weak self] in self?.refreshStatus() }
        panel.contentView = view
        if !panel.setFrameUsingName("DFTimerPanel"), let s = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: s.maxX - 320, y: s.maxY - 170))
        }
        panel.setFrameAutosaveName("DFTimerPanel")
        panel.orderFrontRegardless()

        installHotKeyHandler()
        let lapOK = registerHotKey(id: 1, keyCode: kVK_Space, mods: hyper) { [weak self] in self?.view.lap() }
        registerHotKey(id: 2, keyCode: kVK_ANSI_P, mods: hyper) { [weak self] in self?.view.toggle() }
        registerHotKey(id: 3, keyCode: kVK_ANSI_R, mods: hyper) { [weak self] in self?.view.reset() }
        let fbOK = registerHotKey(id: 4, keyCode: kVK_Space, mods: controlKey | shiftKey) { [weak self] in self?.view.lap() }
        shortcutInfo = "Hyper+Mellemrum: \(lapOK ? "✓" : "✗ optaget")  ·  ⌃⇧Mellemrum: \(fbOK ? "✓" : "✗ optaget")"
        NSLog("DFTimer shortcuts: %@", shortcutInfo)

        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        status.button?.image = NSImage(systemSymbolName: "stopwatch", accessibilityDescription: "Deep Fitness Timer")
        status.button?.imagePosition = .imageLeading
        buildMenu()

        let t = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self, self.watch.running else { return }
            self.view.refresh()
            self.refreshStatus()
        }
        RunLoop.main.add(t, forMode: .common)
        view.refresh()
        refreshStatus()
    }

    private func buildMenu() {
        let m = NSMenu()
        func item(_ title: String, _ action: Selector, _ key: String = "") {
            let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
            i.target = self
            m.addItem(i)
        }
        item("Omgang", #selector(lap))
        item("Start/pause", #selector(toggle))
        item("Nulstil", #selector(reset))
        m.addItem(.separator())
        item("Vis uret", #selector(showPanel))
        item("Skjul uret", #selector(hidePanel))
        m.addItem(.separator())
        let info = NSMenuItem(title: shortcutInfo, action: nil, keyEquivalent: "")
        info.isEnabled = false
        m.addItem(info)
        m.addItem(.separator())
        item("Afslut Deep Fitness Timer", #selector(quit), "q")
        status.menu = m
    }

    func refreshStatus() {
        status.button?.title = watch.elapsed > 0 ? " " + fmt(watch.current) : ""
    }

    @objc func lap() { view.lap() }
    @objc func toggle() { view.toggle() }
    @objc func reset() { view.reset() }
    @objc func showPanel() { panel.orderFrontRegardless() }
    @objc func hidePanel() { panel.orderOut(nil) }
    @objc func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
