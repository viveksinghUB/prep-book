// Draws the Prep Notebook logo (the same climbing-squares mark as the page) as a 1024px macOS icon PNG.
// Usage: swift make-icon.swift out.png
import AppKit

let size: CGFloat = 1024
let out = CommandLine.arguments[1]
let img = NSImage(size: NSSize(width: size, height: size))
img.lockFocus()
let ctx = NSGraphicsContext.current!.cgContext
// macOS icon grid: 824px rounded square centred on a 1024 canvas, with a soft shadow.
let inset: CGFloat = 100, box = size - 2 * inset, u = box / 32
ctx.translateBy(x: 0, y: size); ctx.scaleBy(x: 1, y: -1) // y down, like the SVG
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 14), blur: 28, color: NSColor(white: 0, alpha: 0.28).cgColor)
let bg = CGPath(roundedRect: CGRect(x: inset, y: inset, width: box, height: box), cornerWidth: 8 * u * 1.15, cornerHeight: 8 * u * 1.15, transform: nil)
ctx.addPath(bg)
ctx.setFillColor(NSColor(srgbRed: 0x34/255, green: 0x46/255, blue: 0xd4/255, alpha: 1).cgColor)
ctx.fillPath()
ctx.restoreGState()
// subtle top highlight
ctx.saveGState(); ctx.addPath(bg); ctx.clip()
let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [NSColor(white: 1, alpha: 0.16).cgColor, NSColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: inset), end: CGPoint(x: 0, y: inset + box * 0.55), options: [])
ctx.restoreGState()
func sq(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat) {
    let r = CGRect(x: inset + x * u, y: inset + y * u, width: 6 * u, height: 6 * u)
    ctx.addPath(CGPath(roundedRect: r, cornerWidth: 1.5 * u, cornerHeight: 1.5 * u, transform: nil))
    ctx.setFillColor(NSColor(white: 1, alpha: a).cgColor); ctx.fillPath()
}
for (x, y) in [(5, 5), (13, 5), (5, 13), (21, 21)] { sq(CGFloat(x), CGFloat(y), 0.28) }
for (x, y) in [(5, 21), (13, 21), (13, 13), (21, 13)] { sq(CGFloat(x), CGFloat(y), 1) }
ctx.addEllipse(in: CGRect(x: inset + (24 - 3.6) * u, y: inset + (8 - 3.6) * u, width: 7.2 * u, height: 7.2 * u))
ctx.setFillColor(NSColor(srgbRed: 0x2f/255, green: 0xd0/255, blue: 0xb8/255, alpha: 1).cgColor); ctx.fillPath()
img.unlockFocus()
let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
