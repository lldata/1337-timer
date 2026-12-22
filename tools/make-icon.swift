// Draws the app icon: "13:37" in bordeaux Cascadia Code with a light rim and glow on smoky dark grey, like the clock over a light page.
// Run: swift tools/make-icon.swift  (writes Resources/AppIcon.icon for macOS 26 and
// Resources/Assets.xcassets/AppIcon.appiconset for older macOS)
import AppKit

let side: CGFloat = 1024
// Bordeaux digits with the clock's own glow: dark ink gets a light shadow, as on the clock.
let bordeaux = NSColor(red: 0.72, green: 0.05, blue: 0.17, alpha: 1)
// Smoky dark grey: the clock's tinted glass over a light page.
let smoke = NSColor(srgbRed: 0.25, green: 0.25, blue: 0.27, alpha: 1)

/// The icon at px pixels. With background the digits sit in Apple's 824 pt rounded square (the
/// pre-macOS 26 icon); without it the digits fill the whole canvas, which macOS 26 maps onto its shape.
func render(_ px: Int, background: Bool = true) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: side, height: side)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let body = background ? NSRect(x: 100, y: 100, width: 824, height: 824) : NSRect(x: 0, y: 0, width: side, height: side)
    if background {
        smoke.setFill()
        NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185).fill()
    }
    let text = "13:37" as NSString
    let font = NSFont(name: "CascadiaCode-Regular_Bold", size: 100) ?? .monospacedSystemFont(ofSize: 100, weight: .bold)
    let w100 = text.size(withAttributes: [.font: font]).width
    // As large as the shape allows: the rounded corners leave the full width free across the middle.
    let size = 100 * (body.width * 0.92) / w100
    let f = NSFont(descriptor: font.fontDescriptor, size: size)!
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.white.withAlphaComponent(0.9)
    shadow.shadowBlurRadius = max(2, size * 0.06)
    shadow.shadowOffset = .zero
    let sz = text.size(withAttributes: [.font: f])
    // Centre the digits on their real height, not the line box.
    let at = NSPoint(x: body.midX - sz.width / 2, y: body.midY - f.capHeight / 2 + f.descender)
    // A light rim with the glow round it, then the bordeaux digits on top: readable down to Dock size.
    text.draw(at: at, withAttributes: [.font: f, .strokeColor: NSColor(white: 0.96, alpha: 1), .strokeWidth: 9, .shadow: shadow])
    text.draw(at: at, withAttributes: [.font: f, .foregroundColor: bordeaux])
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

// macOS 26 icon (Icon Composer format): the digits as one flat layer on smoky dark grey (macOS draws icon fills opaque).
let icon = URL(fileURLWithPath: "Resources/AppIcon.icon")
try FileManager.default.createDirectory(at: icon.appendingPathComponent("Assets"), withIntermediateDirectories: true)
try render(1024, background: false).write(to: icon.appendingPathComponent("Assets/1337.png"))
try """
{
  "fill" : { "solid" : "srgb:0.25000,0.25000,0.27000,1.00000" },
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
