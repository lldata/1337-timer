// Draws the app icon: "13:37" in red Cascadia Code on a rounded square that is 85 % transparent.
// Run: swift tools/make-icon.swift  (writes Resources/Assets.xcassets/AppIcon.appiconset)
import AppKit

let side: CGFloat = 1024
func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: side, height: side)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    // Apple's macOS icon grid: an 824 pt rounded square centred on the 1024 pt canvas.
    let body = NSRect(x: 100, y: 100, width: 824, height: 824)
    NSColor.black.withAlphaComponent(0.15).setFill()
    NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185).fill()
    let text = "13:37" as NSString
    let font = NSFont(name: "CascadiaCode-Regular_Bold", size: 100) ?? .monospacedSystemFont(ofSize: 100, weight: .bold)
    let w100 = text.size(withAttributes: [.font: font]).width
    let f = NSFont(descriptor: font.fontDescriptor, size: 100 * (body.width * 0.84) / w100)!
    let attrs: [NSAttributedString.Key: Any] = [.font: f, .foregroundColor: NSColor(red: 1, green: 0.27, blue: 0.23, alpha: 1)]
    let sz = text.size(withAttributes: attrs)
    // Centre the digits on their real height, not the line box.
    let digitH = f.capHeight
    let baseline = body.midY - digitH / 2
    text.draw(at: NSPoint(x: body.midX - sz.width / 2, y: baseline + f.descender), withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let dir = URL(fileURLWithPath: "Resources/Assets.xcassets/AppIcon.appiconset")
try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
var images: [String] = []
for pt in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = "icon_\(pt)x\(pt)\(scale == 2 ? "@2x" : "").png"
        try render(pt * scale).write(to: dir.appendingPathComponent(name))
        images.append(#"{"filename":"\#(name)","idiom":"mac","scale":"\#(scale)x","size":"\#(pt)x\#(pt)"}"#)
    }
}
try #"{"images":[\#(images.joined(separator: ","))],"info":{"author":"xcode","version":1}}"#
    .write(to: dir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
try #"{"info":{"author":"xcode","version":1}}"#
    .write(to: dir.deletingLastPathComponent().appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
print("wrote", images.count, "icons")
