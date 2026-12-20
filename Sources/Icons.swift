// Material Design icons (Apache License 2.0, github.com/google/material-design-icons),
// kept as their 24×24 SVG path data and drawn with a tiny path parser.
import AppKit

enum Icon: String {
    case lap = "M14.4 6L14 4H5v17h2v-7h5.6l.4 2h7V6z"                                   // flag
    case play = "M8 5v14l11-7z"                                                            // play_arrow
    case pause = "M6 19h4V5H6v14zm8-14v14h4V5h-4z"                                         // pause
    case reset = "M12 5V1L7 6l5 5V7c3.31 0 6 2.69 6 6s-2.69 6-6 6-6-2.69-6-6H4c0 4.42 3.58 8 8 8s8-3.58 8-8-3.58-8-8-8z" // replay
    case plus = "M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"                                      // add
    case minus = "M19 13H5v-2h14v2z"                                                       // remove
    case gear = "M19.14 12.94c.04-.3.06-.61.06-.94 0-.32-.02-.64-.07-.94l2.03-1.58c.18-.14.23-.41.12-.61l-1.92-3.32c-.12-.22-.37-.29-.59-.22l-2.39.96c-.5-.38-1.03-.7-1.62-.94l-.36-2.54c-.04-.24-.24-.41-.48-.41h-3.84c-.24 0-.43.17-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96c-.22-.08-.47 0-.59.22L2.74 8.87c-.12.21-.08.47.12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58c-.18.14-.23.41-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32c.12-.22.07-.47-.12-.61l-2.01-1.58zM12 15.6c-1.98 0-3.6-1.62-3.6-3.6s1.62-3.6 3.6-3.6 3.6 1.62 3.6 3.6-1.62 3.6-3.6 3.6z" // settings

    /// The icon as a path in a flipped 24×24 box, scaled into `rect`.
    func path(in rect: NSRect) -> NSBezierPath {
        let p = SVGPath.parse(rawValue)
        let s = min(rect.width, rect.height) / 24
        var t = AffineTransform()
        t.translate(x: rect.midX - 12 * s, y: rect.midY - 12 * s)
        t.scale(s)
        p.transform(using: t)
        p.windingRule = .evenOdd
        return p
    }
}

/// Parses the SVG path commands the icons above use: M L H V C S Z, absolute and relative.
enum SVGPath {
    static func parse(_ d: String) -> NSBezierPath {
        var tokens: [String] = []
        var num = ""
        func flush() { if !num.isEmpty { tokens.append(num); num = "" } }
        for ch in d {
            if ch.isLetter && ch != "e" { flush(); tokens.append(String(ch)) }
            else if ch == "-" { if num.last != "e" { flush() }; num.append(ch) }
            else if ch == "." { if num.contains(".") && num.last != "e" { flush() }; num.append(ch) }
            else if ch == " " || ch == "," { flush() }
            else { num.append(ch) }
        }
        flush()

        let p = NSBezierPath()
        var i = 0, cmd: Character = "M"
        var cur = NSPoint.zero, start = NSPoint.zero, lastCtrl: NSPoint? = nil
        func n() -> CGFloat { defer { i += 1 }; return CGFloat(Double(tokens[i]) ?? 0) }
        while i < tokens.count {
            if let c = tokens[i].first, c.isLetter { cmd = c; i += 1; if c == "z" || c == "Z" { p.close(); cur = start; lastCtrl = nil; continue } }
            let rel = cmd.isLowercase
            let o = rel ? cur : .zero
            switch cmd.uppercased() {
            case "M":
                cur = NSPoint(x: o.x + n(), y: o.y + n()); start = cur; p.move(to: cur)
                cmd = rel ? "l" : "L"; lastCtrl = nil
            case "L": cur = NSPoint(x: o.x + n(), y: o.y + n()); p.line(to: cur); lastCtrl = nil
            case "H": cur = NSPoint(x: (rel ? cur.x : 0) + n(), y: cur.y); p.line(to: cur); lastCtrl = nil
            case "V": cur = NSPoint(x: cur.x, y: (rel ? cur.y : 0) + n()); p.line(to: cur); lastCtrl = nil
            case "C":
                let c1 = NSPoint(x: o.x + n(), y: o.y + n()), c2 = NSPoint(x: o.x + n(), y: o.y + n())
                cur = NSPoint(x: o.x + n(), y: o.y + n()); p.curve(to: cur, controlPoint1: c1, controlPoint2: c2); lastCtrl = c2
            case "S":
                let c1 = lastCtrl.map { NSPoint(x: 2 * cur.x - $0.x, y: 2 * cur.y - $0.y) } ?? cur
                let c2 = NSPoint(x: o.x + n(), y: o.y + n())
                cur = NSPoint(x: o.x + n(), y: o.y + n()); p.curve(to: cur, controlPoint1: c1, controlPoint2: c2); lastCtrl = c2
            default: i += 1
            }
        }
        return p
    }
}
