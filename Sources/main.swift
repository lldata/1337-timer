// 1337 Timer: a transparent stopwatch with laps that floats above every
// app, full-screen spaces included. Built by build.sh or Xcode from Timer1337.xcodeproj.
import AppKit
import Carbon.HIToolbox

// MARK: - Global hot keys (Carbon: works without Accessibility permission)

var hotKeyHandlers: [UInt32: () -> Void] = [:]
var hotKeyRefs: [UInt32: EventHotKeyRef] = [:]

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
    let hkID = EventHotKeyID(signature: OSType(0x3133_3337), id: id) // '1337'
    if let old = hotKeyRefs.removeValue(forKey: id) { UnregisterEventHotKey(old) }
    let st = RegisterEventHotKey(UInt32(keyCode), UInt32(mods), hkID, GetApplicationEventTarget(), 0, &ref)
    if st == noErr, let ref { hotKeyHandlers[id] = f; hotKeyRefs[id] = ref }
    return st == noErr
}

/// The global shortcut for a lap, chosen by the person; pause and reset use its modifiers with P and R.
struct Shortcut {
    var keyCode: Int
    var mods: Int       // Carbon modifier mask
    var key: String     // what the key is called, "Space" for the space bar

    static let standard = Shortcut(keyCode: kVK_Space, mods: controlKey | shiftKey, key: "Space")

    static func load() -> Shortcut {
        let d = UserDefaults.standard
        guard d.object(forKey: "lapKeyCode") != nil, let key = d.string(forKey: "lapKey") else { return .standard }
        return Shortcut(keyCode: d.integer(forKey: "lapKeyCode"), mods: d.integer(forKey: "lapMods"), key: key)
    }

    func save() {
        let d = UserDefaults.standard
        d.set(keyCode, forKey: "lapKeyCode"); d.set(mods, forKey: "lapMods"); d.set(key, forKey: "lapKey")
    }

    /// From a key press with at least one of ⌃ ⌥ ⌘, so plain typing is never taken.
    init?(event: NSEvent) {
        let f = event.modifierFlags
        guard !f.intersection([.control, .option, .command]).isEmpty else { return nil }
        var m = 0
        if f.contains(.control) { m |= controlKey }
        if f.contains(.option) { m |= optionKey }
        if f.contains(.shift) { m |= shiftKey }
        if f.contains(.command) { m |= cmdKey }
        let k = Int(event.keyCode)
        self.init(keyCode: k, mods: m, key: k == kVK_Space ? "Space" : (event.charactersIgnoringModifiers ?? "?").uppercased())
    }

    init(keyCode: Int, mods: Int, key: String) { self.keyCode = keyCode; self.mods = mods; self.key = key }

    var modsText: String {
        let hyper = cmdKey | controlKey | optionKey | shiftKey
        if mods & hyper == hyper { return "Hyper+" }
        return (mods & controlKey != 0 ? "⌃" : "") + (mods & optionKey != 0 ? "⌥" : "")
            + (mods & shiftKey != 0 ? "⇧" : "") + (mods & cmdKey != 0 ? "⌘" : "")
    }
    var text: String { modsText + (key == "Space" ? L("Space") : key) }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    let watch = Stopwatch()
    var panel: Panel!
    var view: TimerView!
    var status: NSStatusItem!
    var shortcutInfo = ""
    var shortcut = Shortcut.load()

    func applicationDidFinishLaunching(_ note: Notification) {
        panel = Panel(contentRect: NSRect(x: 0, y: 0, width: 345, height: 227),
                      styleMask: [.borderless, .nonactivatingPanel, .resizable],
                      backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .statusBar
        applySpaces(panel)
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = false
        panel.minSize = NSSize(width: 140, height: 70)
        view = TimerView(watch: watch)
        view.onChange = { [weak self] in self?.refreshStatus() }
        view.shortcutTitle = { [weak self] in self?.shortcut.text ?? "" }
        view.onRecordShortcut = { [weak self] in self?.recordShortcut() }
        panel.contentView = view
        if !panel.setFrameUsingName("TimerPanel"), let s = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: s.maxX - 365, y: s.maxY - 247))
        }
        panel.setFrameAutosaveName("TimerPanel")
        showPanel()

        // A Dock app needs its own menu bar: the app menu with Quit (⌘Q).
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: L("Quit 1337 Timer"), action: #selector(quit), keyEquivalent: "q").target = self
        let appItem = NSMenuItem()
        appItem.submenu = appMenu
        NSApp.mainMenu = NSMenu()
        NSApp.mainMenu?.addItem(appItem)

        installHotKeyHandler()
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        status.button?.image = NSImage(systemSymbolName: "stopwatch", accessibilityDescription: "1337 Timer")
        status.button?.imagePosition = .imageLeading
        registerShortcuts()

        let t = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self, self.watch.running else { return }
            self.view.refresh()
            self.refreshStatus()
        }
        RunLoop.main.add(t, forMode: .common)
        view.refresh()
        refreshStatus()
    }

    private func registerShortcuts() {
        let s = shortcut
        let lapOK = registerHotKey(id: 1, keyCode: s.keyCode, mods: s.mods) { [weak self] in self?.view.lap() }
        registerHotKey(id: 2, keyCode: kVK_ANSI_P, mods: s.mods) { [weak self] in self?.view.toggle() }
        registerHotKey(id: 3, keyCode: kVK_ANSI_R, mods: s.mods) { [weak self] in self?.view.reset() }
        shortcutInfo = "\(L("Lap")): \(s.text) " + (lapOK ? "✓" : "✗ " + L("taken"))
            + "  ·  \(s.modsText)P  ·  \(s.modsText)R"
        NSLog("1337 Timer shortcuts: %@", shortcutInfo)
        buildMenu()
    }

    /// The clock takes the keyboard and waits for the next shortcut; Esc keeps the old one.
    func recordShortcut() {
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(view)
        view.recordingHint = L("Press the new shortcut – Esc cancels")
        view.onKeyRecorded = { [weak self] e in
            guard let self else { return false }
            if e.keyCode == UInt16(kVK_Escape) { self.endRecording(); return true }
            guard let s = Shortcut(event: e) else { return false }
            self.shortcut = s
            s.save()
            self.registerShortcuts()
            self.endRecording()
            return true
        }
    }

    private func endRecording() {
        view.recordingHint = nil
        view.onKeyRecorded = nil
    }

    private func buildMenu() {
        let m = NSMenu()
        func item(_ title: String, _ action: Selector, _ key: String = "") {
            let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
            i.target = self
            m.addItem(i)
        }
        item(L("Lap"), #selector(lap))
        item(L("Start/pause"), #selector(toggle))
        item(L("Reset"), #selector(reset))
        m.addItem(.separator())
        item(L("Show clock"), #selector(showPanel))
        item(L("Hide clock"), #selector(hidePanel))
        m.addItem(.separator())
        let info = NSMenuItem(title: shortcutInfo, action: nil, keyEquivalent: "")
        info.isEnabled = false
        m.addItem(info)
        m.addItem(.separator())
        item(L("Quit 1337 Timer"), #selector(quit), "q")
        status.menu = m
    }

    func refreshStatus() {
        status.button?.title = watch.elapsed > 0 ? " " + fmt(watch.current) : ""
    }

    @objc func lap() { view.lap() }
    @objc func toggle() { view.toggle() }
    @objc func reset() { view.reset() }
    /// Brings the clock forward, and back onto a screen if a display it was saved on is gone.
    @objc func showPanel() {
        if !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(panel.frame) }), let s = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: s.maxX - panel.frame.width - 20, y: s.maxY - panel.frame.height - 20))
        }
        panel.orderFrontRegardless()
    }

    /// Opening the app again (Dock, Applications, Spotlight) shows the clock.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPanel()
        return false
    }
    @objc func hidePanel() { panel.orderOut(nil) }
    @objc func quit() { NSApp.terminate(nil) }
}

// Defaults until the person picks otherwise: red Cascadia Code on an 85 % see-through background.
// Font and colour picks were once stored under Danish names; move them to the English ones.
let oldNames = ["Afrundet": "Rounded", "Hvid": "White", "Gul": "Yellow", "Rød": "Red", "Grøn": "Green", "Sort": "Black"]
for key in ["font", "color"] {
    if let v = UserDefaults.standard.string(forKey: key), let new = oldNames[v] { UserDefaults.standard.set(new, forKey: key) }
}
UserDefaults.standard.register(defaults: ["font": "Cascadia Code", "color": "Red", "bgTransparency": 85, "allSpaces": true])
// Cascadia Code (SIL Open Font License) ships inside the app so the default font is there on every Mac.
// build.sh keeps the Fonts folder; Xcode copies the file to Resources itself.
for f in (Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: "Fonts") ?? [])
    + (Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []) {
    CTFontManagerRegisterFontsForURL(f as CFURL, .process, nil)
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
