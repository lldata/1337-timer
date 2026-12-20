// Deep Fitness Timer: a transparent stopwatch with laps that floats above every
// app, full-screen spaces included. Built with build.sh (swiftc, no Xcode project).
import AppKit
import Carbon.HIToolbox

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
        let taken = "✗ " + L("taken")
        shortcutInfo = "\(L("Hyper+Space")): \(lapOK ? "✓" : taken)  ·  \(L("⌃⇧Space")): \(fbOK ? "✓" : taken)"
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
        item(L("Quit Deep Fitness Timer"), #selector(quit), "q")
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
