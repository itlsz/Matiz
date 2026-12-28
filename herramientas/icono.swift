import AppKit

let d = CommandLine.arguments[1]
for (n, s) in [
  ("16x16", 16), ("16x16@2x", 32), ("32x32", 32), ("32x32@2x", 64), ("128x128", 128), ("128x128@2x", 256),
  ("256x256", 256), ("256x256@2x", 512), ("512x512", 512), ("512x512@2x", 1024),
] {
  let r = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: s, pixelsHigh: s, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
    isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  let k = CGFloat(s) / 1024
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r)
  let losa = NSBezierPath(
    roundedRect: NSRect(x: 100 * k, y: 100 * k, width: 824 * k, height: 824 * k), xRadius: 190 * k, yRadius: 190 * k)
  NSGradient(
    starting: NSColor(red: 0.20, green: 0.16, blue: 0.48, alpha: 1),
    ending: NSColor(red: 0.05, green: 0.05, blue: 0.15, alpha: 1))!.draw(in: losa, angle: -90)
  let C = [
    NSColor(red: 0.16, green: 0.88, blue: 1, alpha: 1), NSColor(red: 0.36, green: 0.62, blue: 1, alpha: 1),
    NSColor(red: 1, green: 0.80, blue: 0.28, alpha: 1), NSColor(red: 0.80, green: 0.42, blue: 1, alpha: 1),
    NSColor(red: 1, green: 0.30, blue: 0.72, alpha: 1),
  ]
  for (n, b) in [(0.0, 1.0), (0.42, 0.46), (0.16, 0.46), (0.42, 0.46), (0.0, 1.0)].enumerated() {
    let R = NSRect(x: (232 + Double(n) * 118) * k, y: (270 + b.0 * 484) * k, width: 88 * k, height: b.1 * 484 * k)
    let p = NSBezierPath(roundedRect: R, xRadius: 44 * k, yRadius: 44 * k)
    NSGraphicsContext.saveGraphicsState()
    let h = NSShadow()
    h.shadowColor = C[n].withAlphaComponent(0.55)
    h.shadowBlurRadius = 46 * k
    h.set()
    C[n].setFill()
    p.fill()
    NSGraphicsContext.restoreGraphicsState()
  }
  NSGraphicsContext.restoreGraphicsState()
  try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(d)/icon_\(n).png"))
}
