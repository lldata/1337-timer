// Draws the app icon: "13:37" in deep bordeaux Cascadia Code on light smoke grey, like the clock at 85 %
// see-through over a white page.
// Run: swift tools/make-icon.swift  (writes Resources/AppIcon.icon for macOS 26 and
// Resources/Assets.xcassets/AppIcon.appiconset for older macOS)
import AppKit

CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: "Resources/Fonts/CascadiaCode.ttf") as CFURL, .process, nil)
let side: CGFloat = 1024
let smokeTop = NSColor(white: 0.95, alpha: 1), smokeBottom = NSColor(white: 0.80, alpha: 1)
let inkTop = NSColor(red: 0.70, green: 0.07, blue: 0.18, alpha: 1), inkBottom = NSColor(red: 0.46, green: 0.02, blue: 0.10, alpha: 1)

/// "13:37" as one path in font f, with its left baseline at origin.
func digits(_ f: NSFont, at origin: NSPoint) -> NSBezierPath {
    let storage = NSTextStorage(string: "13:37", attributes: [.font: f])
    let layout = NSLayoutManager(); storage.addLayoutManager(layout)
    let container = NSTextContainer(size: NSSize(width: 100_000, height: 100_000)); layout.addTextContainer(container)
    let range = layout.glyphRange(for: container)
    var glyphs = [CGGlyph](repeating: 0, count: range.length)
    layout.getGlyphs(in: range, glyphs: &glyphs, properties: nil, characterIndexes: nil, bidiLevels: nil)
    let path = NSBezierPath()
    for i in 0..<range.length {
        path.move(to: NSPoint(x: origin.x + layout.location(forGlyphAt: i).x, y: origin.y))
        path.append(withCGGlyph: glyphs[i], in: f)
    }
    return path
}

/// The icon at px pixels. With frame the icon sits in Apple's 824 pt rounded square (the pre-macOS 26
/// icon); without it the picture fills the whole canvas, which macOS 26 maps onto its own shape.
func render(_ px: Int, frame: Bool = true) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: side, height: side)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let body = frame ? NSRect(x: 100, y: 100, width: 824, height: 824) : NSRect(x: 0, y: 0, width: side, height: side)
    let shape = frame ? NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185) : NSBezierPath(rect: body)
    NSGradient(starting: smokeTop, ending: smokeBottom)!.draw(in: shape, angle: -90)

    let font = NSFont(name: "CascadiaCode-Regular_Bold", size: 100) ?? .monospacedSystemFont(ofSize: 100, weight: .bold)
    // As large as the shape allows: the rounded corners leave nearly the full width free across the middle.
    let size = 100 * (body.width * 0.88) / ("13:37" as NSString).size(withAttributes: [.font: font]).width
    let f = NSFont(descriptor: font.fontDescriptor, size: size)!
    let width = ("13:37" as NSString).size(withAttributes: [.font: f]).width
    let path = digits(f, at: NSPoint(x: body.midX - width / 2, y: body.midY - f.capHeight / 2))

    // A soft shadow under the digits, then the digits in a bordeaux gradient.
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.4)
    shadow.shadowBlurRadius = size * 0.05
    shadow.shadowOffset = NSSize(width: 0, height: -size * 0.03)
    NSGraphicsContext.saveGraphicsState(); shadow.set(); inkBottom.setFill(); path.fill(); NSGraphicsContext.restoreGraphicsState()
    NSGraphicsContext.saveGraphicsState(); path.addClip()
    NSGradient(starting: inkTop, ending: inkBottom)!.draw(in: path.bounds, angle: -90)
    NSGraphicsContext.restoreGraphicsState()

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

// macOS 26 icon (Icon Composer format): the digits as one flat layer holding the whole picture, background included (macOS draws icon fills opaque).
let icon = URL(fileURLWithPath: "Resources/AppIcon.icon")
try FileManager.default.createDirectory(at: icon.appendingPathComponent("Assets"), withIntermediateDirectories: true)
try render(1024, frame: false).write(to: icon.appendingPathComponent("Assets/1337.png"))
try """
{
  "fill" : { "solid" : "srgb:0.87500,0.87500,0.87500,1.00000" },
  "groups" : [
    {
      "layers" : [ { "glass" : false, "image-name" : "1337.png", "name" : "1337" } ],
      "shadow" : { "kind" : "none", "opacity" : 0 },
      "translucency" : { "enabled" : false, "value" : 0 }
    }
  ],
  "supported-platforms" : { "squares" : [ "macOS" ] }
}
""".write(to: icon.appendingPathComponent("icon.json"), atomically: true, encoding: .utf8)
print("wrote AppIcon.icon")
