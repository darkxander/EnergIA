// Draws docs/social-preview.png, the image shown when the repository's link is shared.
//
//   swiftc tools/social-preview.swift -o /tmp/social-preview && /tmp/social-preview docs/social-preview.png
//
// The figures are those of the page's sample data. After a change, the image must be
// uploaded again by hand in the repository settings (General → Social preview).

import AppKit

let W: CGFloat = 1280, H: CGFloat = 640
let out = CommandLine.arguments[1]
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8,
  samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H)
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
  NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
}
// Coordinates from the top-left corner, like the page.
func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSRect { NSRect(x: x, y: H - y - h, width: w, height: h) }
func fill(_ r: NSRect, _ c: NSColor, radius: CGFloat = 0, stroke: NSColor? = nil) {
  let path = NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius)
  c.setFill(); path.fill()
  if let s = stroke { s.setStroke(); path.lineWidth = 1.5; path.stroke() }
}
func text(_ s: String, _ x: CGFloat, _ y: CGFloat, size: CGFloat, weight: NSFont.Weight = .regular, _ c: NSColor) {
  let attributed = NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: c])
  let bounds = attributed.size()
  attributed.draw(at: NSPoint(x: x, y: H - y - bounds.height))
}

let page = color(0xf9f9f7), surface = color(0xfcfcfb), primary = color(0x0b0b0b), secondary = color(0x52514e)
let border = color(0x0b0b0b, 0.12), blue = color(0x2a78d6), orange = color(0xeb6834), green = color(0x1baf7a)

fill(rect(0, 0, W, H), page)
text("EnergIA", 80, 62, size: 92, weight: .bold, primary)
text("What your AI usage amounts to,", 84, 176, size: 34, secondary)
text("in energy, CO₂, water and euros.", 84, 220, size: 34, secondary)

// The four tiles, with the figures of the sample data.
let tiles = [("Energy", "2.87 kWh"), ("CO₂", "1.31 kg CO₂e"), ("Water", "12.9 L"), ("Cost at API prices", "€54.50")]
let tileW: CGFloat = 262, gap: CGFloat = 24, top: CGFloat = 300
for (index, tile) in tiles.enumerated() {
  let x = 80 + CGFloat(index) * (tileW + gap)
  fill(rect(x, top, tileW, 132), surface, radius: 16, stroke: border)
  text(tile.0, x + 22, top + 20, size: 22, secondary)
  text(tile.1, x + 22, top + 56, size: 36, weight: .bold, primary)
}

// A small stacked chart on the right, as on the page.
let totals: [CGFloat] = [100, 105, 133, 134, 158, 192, 199, 227, 233, 287, 274, 240, 299, 290]
let first: [CGFloat] = [70, 77, 96, 96, 121, 137, 151, 160, 169, 211, 189, 162, 216, 213]
let chartX: CGFloat = 800, chartBottom: CGFloat = 258, chartH: CGFloat = 170, barW: CGFloat = 20, step: CGFloat = 29
for index in 0..<totals.count {
  let x = chartX + CGFloat(index) * step
  let whole = totals[index] / 300 * chartH, lower = first[index] / 300 * chartH
  fill(rect(x, chartBottom - whole, barW, whole - lower - 2), orange, radius: 3)
  fill(rect(x, chartBottom - lower, barW, lower), blue, radius: 3)
}

// The line of an alert threshold, with its coloured dot (green: below three quarters of it).
fill(rect(86, 458, 14, 14), green, radius: 7)
text("Today: 7.87 Wh, which is 16% of the 50 Wh threshold.", 110, 450, size: 23, secondary)

text("ChatGPT · Claude · Gemini · Mistral · Copilot · Claude Code", 84, 500, size: 27, weight: .medium, primary)
text("Free and open source. Your files are analysed in your browser and never sent.", 84, 544, size: 24, secondary)
text("darkxander.github.io/EnergIA", 84, 584, size: 24, weight: .medium, blue)

NSGraphicsContext.current?.flushGraphics()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
