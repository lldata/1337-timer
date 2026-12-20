import AppKit

// MARK: - Window

final class Panel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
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

/// A round button that draws one Material icon in white.
final class IconButton: NSButton {
    var icon: Icon { didSet { needsDisplay = true } }
    var fill: NSColor
    private var over = false { didSet { needsDisplay = true } }

    init(_ icon: Icon, fill: NSColor = NSColor.white.withAlphaComponent(0.16), tip: String, target: AnyObject, action: Selector) {
        self.icon = icon
        self.fill = fill
        super.init(frame: .zero)
        isBordered = false
        title = ""
        toolTip = tip
        self.target = target
        self.action = action
    }
    required init?(coder: NSCoder) { fatalError() }

    override var isFlipped: Bool { true }
    override func updateTrackingAreas() {
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }
    override func mouseEntered(with event: NSEvent) { over = true }
    override func mouseExited(with event: NSEvent) { over = false }
    override func draw(_ dirtyRect: NSRect) {
        let bg = over ? fill.blended(withFraction: 0.25, of: .white) ?? fill : fill
        bg.setFill()
        NSBezierPath(ovalIn: bounds).fill()
        NSColor.white.setFill()
        icon.path(in: bounds.insetBy(dx: bounds.width * 0.2, dy: bounds.height * 0.2)).fill()
    }
}

// MARK: - Look (font and colour), remembered

/// A user-visible text in the language macOS runs in (Resources/<lang>.lproj/Localizable.strings), English otherwise.
func L(_ key: String) -> String { Bundle.main.localizedString(forKey: key, value: key, table: nil) }

/// `name` is the remembered id (the first choices were saved under Danish names); `title` is what the menu shows.
struct FontChoice { let name: String; let title: String; let make: (CGFloat) -> NSFont }
struct ColorChoice { let name: String; let key: String; let color: NSColor; var title: String { L(key) } }

let fontChoices: [FontChoice] = {
    func named(_ ps: String) -> ((CGFloat) -> NSFont)? {
        NSFont(name: ps, size: 12) == nil ? nil : { NSFont(name: ps, size: $0)! }
    }
    // The bold of a family, for a font whose named instances differ between installs.
    func bold(_ family: String) -> ((CGFloat) -> NSFont)? {
        let m = NSFontManager.shared
        return m.font(withFamily: family, traits: .boldFontMask, weight: 9, size: 12) == nil ? nil
            : { m.font(withFamily: family, traits: .boldFontMask, weight: 9, size: $0)! }
    }
    let system: (CGFloat) -> NSFont = { .systemFont(ofSize: $0, weight: .heavy) }
    let rounded: (CGFloat) -> NSFont = { s in
        let f = NSFont.systemFont(ofSize: s, weight: .heavy)
        return f.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor: $0, size: s) } ?? f
    }
    let list: [(String, ((CGFloat) -> NSFont)?)] = [
        ("System", system),
        ("Rounded", rounded),
        ("Mono", { .monospacedSystemFont(ofSize: $0, weight: .heavy) }),
        ("Avenir Next", named("AvenirNext-Heavy")),
        ("Futura", named("Futura-Bold")),
        ("Helvetica Neue", named("HelveticaNeue-Bold")),
        ("DIN", named("DINAlternate-Bold")),
        ("Cascadia Code", named("CascadiaCode-Regular_Bold") ?? bold("Cascadia Code")),
        ("Menlo", named("Menlo-Bold")),
        ("Monaco", named("Monaco")),
        ("PT Mono", named("PTMono-Bold")),
        ("Courier New", named("CourierNewPS-BoldMT")),
        ("Georgia", named("Georgia-Bold")),
        ("Chalkboard", named("ChalkboardSE-Bold")),
    ]
    let titles = ["System": L("System"), "Rounded": L("Rounded"), "Mono": L("Mono")]
    return list.compactMap { n, f in f.map { FontChoice(name: n, title: titles[n] ?? n, make: $0) } }
}()

let colorChoices: [ColorChoice] = [
    ColorChoice(name: "White", key: "White", color: .white),
    ColorChoice(name: "Yellow", key: "Yellow", color: NSColor(red: 1, green: 0.84, blue: 0.04, alpha: 1)),
    ColorChoice(name: "Orange", key: "Orange", color: NSColor(red: 1, green: 0.62, blue: 0.04, alpha: 1)),
    ColorChoice(name: "Red", key: "Red", color: NSColor(red: 1, green: 0.27, blue: 0.23, alpha: 1)),
    ColorChoice(name: "Pink", key: "Pink", color: NSColor(red: 1, green: 0.22, blue: 0.37, alpha: 1)),
    ColorChoice(name: "Green", key: "Green", color: NSColor(red: 0.19, green: 0.82, blue: 0.35, alpha: 1)),
    ColorChoice(name: "Cyan", key: "Cyan", color: NSColor(red: 0.39, green: 0.82, blue: 1, alpha: 1)),
    ColorChoice(name: "Black", key: "Black", color: .black),
]

/// How see-through the background behind the digits is, in percent: 100 is no background at all.
let transparencyChoices: [Int] = [100, 85, 70, 55, 40, 25, 10, 0]

/// The chosen font with monospaced digits, so the clock does not jiggle as it ticks.
/// On every desktop and over full-screen apps, or only on the desktop where the clock was put.
func applySpaces(_ w: NSWindow) {
    w.collectionBehavior = UserDefaults.standard.bool(forKey: "allSpaces")
        ? [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        : [.fullScreenAuxiliary, .ignoresCycle]
}

func clockFont(_ c: FontChoice, _ size: CGFloat) -> NSFont {
    let f = c.make(size)
    let d = f.fontDescriptor.addingAttributes([.featureSettings: [[
        NSFontDescriptor.FeatureKey.typeIdentifier: kNumberSpacingType,
        NSFontDescriptor.FeatureKey.selectorIdentifier: kMonospacedNumbersSelector,
    ]]])
    return NSFont(descriptor: d, size: size) ?? f
}

/// How far the digit 0 reaches above the baseline: in some fonts digits stand taller than capitals.
func digitTop(_ f: NSFont) -> CGFloat {
    var ch: UniChar = 0x30, g: CGGlyph = 0
    guard CTFontGetGlyphsForCharacters(f as CTFont, &ch, &g, 1) else { return f.capHeight }
    var r = CGRect.zero
    CTFontGetBoundingRectsForGlyphs(f as CTFont, .horizontal, &g, &r, 1)
    return max(f.capHeight, r.maxY)
}

// MARK: - Clock view

final class TimerView: NSView {
    let watch: Stopwatch
    var onChange: () -> Void = {}
    private let d = UserDefaults.standard
    private let dot = NSView()
    private let close = CloseLight(title: "", target: nil, action: nil)
    private var lapButton: IconButton!, goButton: IconButton!, resetButton: IconButton!
    private var gearButton: IconButton!, minusButton: IconButton!, plusButton: IconButton!
    var hovered = false { didSet { applyHover() } }
    var shortcutTitle: () -> String = { "" }
    var onRecordShortcut: () -> Void = {}
    /// While set, the next key press goes here first; it answers whether it used the press.
    var onKeyRecorded: ((NSEvent) -> Bool)?
    var recordingHint: String? { didSet { needsDisplay = true } }

    private var font: FontChoice { fontChoices.first { $0.name == d.string(forKey: "font") } ?? fontChoices[0] }
    private var color: ColorChoice { colorChoices.first { $0.name == d.string(forKey: "color") } ?? colorChoices[0] }
    private var transparency: Int { d.object(forKey: "bgTransparency") as? Int ?? 100 }

    init(watch: Stopwatch) {
        self.watch = watch
        super.init(frame: .zero)
        wantsLayer = true
        dot.wantsLayer = true
        dot.layer?.backgroundColor = NSColor(red: 0.9, green: 0.28, blue: 0.18, alpha: 1).cgColor
        dot.layer?.cornerRadius = 4
        dot.layer?.borderColor = NSColor.white.cgColor
        dot.layer?.borderWidth = 1
        addSubview(dot)
        close.isBordered = false
        close.target = self
        close.action = #selector(hide)
        close.toolTip = L("Close (show it again from the stopwatch in the menu bar)")
        addSubview(close)

        let red = NSColor(red: 0.9, green: 0.28, blue: 0.18, alpha: 1)
        lapButton = IconButton(.lap, fill: red, tip: "\(L("Lap")) – \(L("Space"))", target: self, action: #selector(lap))
        goButton = IconButton(.play, tip: "\(L("Start/pause")) – P", target: self, action: #selector(toggle))
        resetButton = IconButton(.reset, tip: "\(L("Reset")) – R", target: self, action: #selector(reset))
        let small = NSColor.white.withAlphaComponent(0.12)
        gearButton = IconButton(.gear, fill: small, tip: L("Font and colour"), target: self, action: #selector(showLook))
        minusButton = IconButton(.minus, fill: small, tip: L("Smaller"), target: self, action: #selector(smaller))
        plusButton = IconButton(.plus, fill: small, tip: L("Larger"), target: self, action: #selector(bigger))
        [lapButton, goButton, resetButton, gearButton, minusButton, plusButton].forEach { addSubview($0!) }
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
        if let rec = onKeyRecorded { if rec(event) { return } }
        if recordingHint != nil { NSSound.beep(); return }
        if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty { return super.keyDown(with: event) }
        switch event.charactersIgnoringModifiers?.lowercased() {
        case " ": if !event.isARepeat { lap() }
        case "p": toggle()
        case "r": reset()
        default: super.keyDown(with: event)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        // The chosen background; never fully transparent, as a clear pixel would let clicks and hover fall through.
        let bgAlpha = max(0.006, 1 - CGFloat(transparency) / 100)
        let darkInk = (color.color.usingColorSpace(.sRGB).map { 0.299 * $0.redComponent + 0.587 * $0.greenComponent + 0.114 * $0.blueComponent } ?? 1) < 0.4
        (darkInk ? NSColor.white : NSColor.black).withAlphaComponent(hovered ? max(0.55, bgAlpha) : bgAlpha).setFill()
        NSBezierPath(roundedRect: bounds, xRadius: 14, yRadius: 14).fill()

        // The running lap fills the window (leaving room for the controls while they show); what height is
        // left holds the total and then the laps, newest first, as many as fit.
        let avail = NSRect(x: 4, y: hovered ? 28 : 4, width: bounds.width - 8,
                           height: bounds.height - (hovered ? 28 + 40 : 8))
        let text = fmt(watch.current)
        let template = String(text.map { $0.isNumber ? "0" : $0 })
        let ref = clockFont(font, 100)
        let refW = (template as NSString).size(withAttributes: [.font: ref]).width
        let cap = digitTop(ref) / 100
        let size = max(10, min(avail.width * 0.97 / (refW / 100), avail.height / cap))
        let f = clockFont(font, size)

        let lineSize = max(11, min(size * 0.2, 30))
        let lf = clockFont(font, lineSize)
        let lineCap = digitTop(lf)
        let step = lineSize * 1.3
        let gap = max(6, size * 0.1)
        var room = avail.height - cap * size
        // Each line is (lap number or nil for the total, time).
        var lines: [(String?, String)] = []
        if room >= gap + lineCap {
            lines.append((nil, fmt(watch.elapsed)))
            room -= gap + lineCap
            for (i, t) in watch.laps.enumerated().reversed() {
                if room < step { break }
                lines.append(("\(i + 1)", fmt(t)))
                room -= step
            }
        }

        let ink = color.color
        let shadow = NSShadow()
        shadow.shadowColor = (darkInk ? NSColor.white : NSColor.black).withAlphaComponent(0.85)
        shadow.shadowBlurRadius = max(3, size * 0.04)
        shadow.shadowOffset = .zero

        let blockH = cap * size + (lines.isEmpty ? 0 : gap + lineCap + CGFloat(lines.count - 1) * step)
        let top = avail.midY - blockH / 2
        let attrs: [NSAttributedString.Key: Any] = [.font: f, .foregroundColor: ink, .shadow: shadow]
        let w = (text as NSString).size(withAttributes: attrs).width
        // In a flipped view a string is drawn from the top of its line box: lift it by the space above the digits.
        (text as NSString).draw(at: NSPoint(x: bounds.midX - w / 2, y: top - (f.ascender - digitTop(f))), withAttributes: attrs)

        // A centred table: numbers right-aligned in one column, " · ", times right-aligned in the next,
        // the total in the time column. Monospaced digits keep the columns straight.
        let width = { (t: String) in (t as NSString).size(withAttributes: [.font: lf]).width }
        let numW = lines.compactMap { $0.0 }.map(width).max() ?? 0
        let sep = " · "
        let sepW = numW > 0 ? width(sep) : 0
        let timeW = lines.map { width($0.1) }.max() ?? 0
        let right = bounds.midX + (numW + sepW + timeW) / 2
        var y = top + cap * size + gap
        for (k, line) in lines.enumerated() {
            let la: [NSAttributedString.Key: Any] = [.font: lf, .foregroundColor: ink.withAlphaComponent(k == 0 ? 0.95 : 0.7), .shadow: shadow]
            let baseY = y - (lf.ascender - lineCap)
            (line.1 as NSString).draw(at: NSPoint(x: right - width(line.1), y: baseY), withAttributes: la)
            if let n = line.0 {
                let numRight = right - timeW - sepW
                (n as NSString).draw(at: NSPoint(x: numRight - width(n), y: baseY), withAttributes: la)
                (sep as NSString).draw(at: NSPoint(x: numRight, y: baseY), withAttributes: la)
            }
            y += step
        }

        if let hint = recordingHint {
            NSColor.black.withAlphaComponent(0.8).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 14, yRadius: 14).fill()
            let p = NSMutableParagraphStyle(); p.alignment = .center
            let ha: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: max(12, min(bounds.height / 7, 20)), weight: .semibold),
                                                     .foregroundColor: NSColor.white, .paragraphStyle: p]
            let r = bounds.insetBy(dx: 12, dy: 0)
            let h = (hint as NSString).boundingRect(with: r.size, options: .usesLineFragmentOrigin, attributes: ha).height
            (hint as NSString).draw(with: NSRect(x: r.minX, y: bounds.midY - h / 2, width: r.width, height: h),
                                    options: .usesLineFragmentOrigin, attributes: ha)
        }
    }

    override func layout() {
        super.layout()
        let w = bounds.width, h = bounds.height
        dot.frame = NSRect(x: 8, y: 8, width: 8, height: 8)
        close.frame = NSRect(x: 9, y: 9, width: 12, height: 12)
        let s: CGFloat = 18
        plusButton.frame = NSRect(x: w - 7 - s, y: 6, width: s, height: s)
        minusButton.frame = NSRect(x: w - 7 - 2 * s - 5, y: 6, width: s, height: s)
        gearButton.frame = NSRect(x: w - 7 - 3 * s - 10, y: 6, width: s, height: s)
        let b: CGFloat = 30, gap: CGFloat = 10
        let x0 = (w - (3 * b + 2 * gap)) / 2
        for (k, btn) in [lapButton!, goButton!, resetButton!].enumerated() {
            btn.frame = NSRect(x: x0 + CGFloat(k) * (b + gap), y: h - b - 6, width: b, height: b)
        }
    }

    private func applyHover() {
        [close, lapButton, goButton, resetButton, gearButton, minusButton, plusButton].forEach { $0?.isHidden = !hovered }
        refresh()
    }

    func refresh() {
        goButton.icon = watch.running ? .pause : .play
        dot.isHidden = !watch.running || hovered
        needsDisplay = true
    }

    // MARK: Font and colour menu

    @objc func showLook() {
        let m = NSMenu()
        let fontItem = NSMenuItem(title: L("Font"), action: nil, keyEquivalent: "")
        let fm = NSMenu()
        for c in fontChoices {
            let i = NSMenuItem(title: c.title, action: #selector(pickFont(_:)), keyEquivalent: "")
            i.target = self
            i.representedObject = c.name
            i.state = c.name == font.name ? .on : .off
            i.attributedTitle = NSAttributedString(string: c.title, attributes: [.font: clockFont(c, 14)])
            fm.addItem(i)
        }
        fontItem.submenu = fm
        m.addItem(fontItem)
        let colorItem = NSMenuItem(title: L("Colour"), action: nil, keyEquivalent: "")
        let cm = NSMenu()
        for c in colorChoices {
            let i = NSMenuItem(title: c.title, action: #selector(pickColor(_:)), keyEquivalent: "")
            i.target = self
            i.representedObject = c.name
            i.state = c.name == color.name ? .on : .off
            i.image = NSImage(size: NSSize(width: 14, height: 14), flipped: false) { r in
                c.color.setFill(); NSBezierPath(ovalIn: r.insetBy(dx: 1, dy: 1)).fill()
                NSColor.gray.setStroke(); NSBezierPath(ovalIn: r.insetBy(dx: 1, dy: 1)).stroke()
                return true
            }
            cm.addItem(i)
        }
        colorItem.submenu = cm
        m.addItem(colorItem)
        let alphaItem = NSMenuItem(title: L("Background"), action: nil, keyEquivalent: "")
        let am = NSMenu()
        let current = transparency
        for t in transparencyChoices {
            let i = NSMenuItem(title: t == 100 ? "100 % (\(L("no background")))" : t == 0 ? "0 % (\(L("solid")))" : "\(t) %", action: #selector(pickTransparency(_:)), keyEquivalent: "")
            i.target = self
            i.tag = t
            i.state = t == current ? .on : .off
            am.addItem(i)
        }
        alphaItem.submenu = am
        m.addItem(alphaItem)
        m.addItem(.separator())
        let sc = NSMenuItem(title: "\(L("Shortcut")): \(shortcutTitle())", action: nil, keyEquivalent: "")
        sc.isEnabled = false
        m.addItem(sc)
        let all = NSMenuItem(title: L("Show on all desktops"), action: #selector(toggleAllSpaces), keyEquivalent: "")
        all.target = self
        all.state = d.bool(forKey: "allSpaces") ? .on : .off
        m.addItem(all)
        m.addItem(.separator())
        let rec = NSMenuItem(title: L("Record a new shortcut…"), action: #selector(recordShortcut), keyEquivalent: "")
        rec.target = self
        m.addItem(rec)
        m.popUp(positioning: nil, at: NSPoint(x: 0, y: gearButton.bounds.height + 4), in: gearButton)
    }

    @objc func pickFont(_ i: NSMenuItem) { d.set(i.representedObject as? String, forKey: "font"); needsDisplay = true }
    @objc func recordShortcut() { onRecordShortcut() }
    @objc func toggleAllSpaces() {
        d.set(!d.bool(forKey: "allSpaces"), forKey: "allSpaces")
        if let w = window { applySpaces(w) }
    }
    @objc func pickTransparency(_ i: NSMenuItem) { d.set(i.tag, forKey: "bgTransparency"); needsDisplay = true }
    @objc func pickColor(_ i: NSMenuItem) { d.set(i.representedObject as? String, forKey: "color"); needsDisplay = true }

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
