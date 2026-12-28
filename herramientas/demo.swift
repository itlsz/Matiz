// Dibuja la demostración del README con la ventana real de Matiz y datos de muestra. No toca el audio. Uso:
// herramientas/demo.sh
import AppKit
import SwiftUI

MainActor.assumeIsolated {
  let carpeta = CommandLine.arguments[1]
  let fps = 20.0
  let dura = 10.5
  let app = NSApplication.shared
  app.setActivationPolicy(.prohibited)
  let m = Mezcla()
  let novedades = Novedades()
  m.inicio = true
  novedades.muestra("")
  func ficha(_ n: String, _ p: String, _ v: Double) -> Ficha {
    let i = NSWorkspace.shared.icon(forFile: p)
    return Ficha(id: n, nombre: n, icono: i, vol: v, mudo: false, suena: true, color: tinte(i))
  }
  m.apps = [
    ficha("FaceTime", "/System/Applications/FaceTime.app", 1),
    ficha("Safari", "/System/Cryptexes/App/System/Applications/Safari.app", 0.8),
    ficha("Spotify", "/Applications/Spotify.app", 1),
  ]
  let v = NSHostingView(
    rootView: Panel(m: m, novedades: novedades).background(
      LinearGradient(
        colors: [Color(red: 0.15, green: 0.13, blue: 0.34), Color(red: 0.06, green: 0.06, blue: 0.16)],
        startPoint: .top, endPoint: .bottom)))
  let t = v.fittingSize
  let ven = NSWindow(
    contentRect: NSRect(origin: .zero, size: t), styleMask: .borderless, backing: .buffered, defer: false)
  ven.appearance = NSAppearance(named: .darkAqua)
  ven.contentView = v
  let W = 760.0
  let H = 426.0
  let k = 1.5
  let px = W - t.width - 34
  let arriba = 44.0
  let n = Double(m.apps.count)
  let cabeza = 26.0 + 18 + 42
  let alto = (t.height - 36 - cabeza - 18 * n) / n  // título y ecualizador cerrado
  // borde de abajo de la fila, desde arriba
  func fila(_ i: Int) -> Double { arriba + 18 + cabeza + Double(i + 1) * (18 + alto) }
  func barra(_ i: Int, _ q: Double) -> CGPoint { CGPoint(x: px + 76 + 246 * q, y: fila(i) - 14) }
  func icono(_ i: Int) -> CGPoint { CGPoint(x: px + 41, y: fila(i) - 22) }
  let eme = CGPoint(x: px + t.width / 2, y: 16)
  let ruta: [(Double, CGPoint)] = [
    (0, CGPoint(x: 300, y: 320)), (0.9, eme), (1.7, eme), (2.4, barra(2, 0.97)), (2.7, barra(2, 0.97)),
    (4.3, barra(2, 0.28)), (5.0, barra(2, 0.28)), (5.7, icono(1)), (7.4, icono(1)), (7.9, icono(1)), (9.4, icono(1)),
    (10.5, CGPoint(x: 300, y: 320)),
  ]
  func suave(_ x: Double) -> Double {
    let x = min(1, max(0, x))
    return x * x * (3 - 2 * x)
  }
  func donde(_ s: Double) -> CGPoint {
    for j in 1..<ruta.count where s <= ruta[j].0 {
      let (a, p) = ruta[j - 1]
      let (b, q) = ruta[j]
      let x = suave((s - a) / (b - a))
      return CGPoint(x: p.x + (q.x - p.x) * x, y: p.y + (q.y - p.y) * x)
    }
    return ruta.last!.1
  }
  let textos: [(Double, String, String)] = [
    (0, T("Haz clic\nen la M", "Click\nthe M"), T("Está en la barra de menú", "It’s in your menu bar")),
    (2.0, T("Arrastra\npara bajar", "Drag\nto turn down"), T("La llamada sigue igual", "The call stays the same")),
    (5.2, T("Un clic\ny silencio", "One click\nto mute"), T("Solo se calla esa app", "Only that app goes quiet")),
    (7.6, T("Otro clic\ny vuelve", "Click again\nto unmute"), T("Con el mismo volumen", "At the same volume")),
  ]
  func letra(_ z: Double, _ w: NSFont.Weight) -> NSFont {
    let f = NSFont.systemFont(ofSize: z, weight: w)
    return NSFont(descriptor: f.fontDescriptor.withDesign(.rounded)!, size: z)!
  }
  let clics = [1.2, 5.95, 7.9]
  for c in 0..<Int(dura * fps) {
    let s = Double(c) / fps
    let p = donde(s)
    let abierta = s >= 1.25 && s < 10.1
    m.niveles.entrada = 1 - pow(1 - min(1, max(0, (s - 1.25) / 0.45)), 3)
    m.apps[2].vol = s < 2.7 ? 1 : s < 4.3 ? min(1, max(0.28, (p.x - px - 76) / 246)) : 0.28
    if s >= 2.7 && s < 4.3 && m.apps[2].vol > 0.985 { m.apps[2].vol = 1 }
    m.apps[1].mudo = s >= 5.95 && s < 7.9
    func pulso(_ a: Double, _ b: Double) -> Double {
      0.62 + 0.3 * abs(sin(2 * .pi * s * a / 10.5)) * abs(cos(2 * .pi * s * b / 10.5))
    }
    m.niveles.v = ["FaceTime": pulso(9, 4), "Safari": pulso(7, 5), "Spotify": pulso(12, 3)]
    RunLoop.main.run(until: Date().addingTimeInterval(0.012))
    v.layoutSubtreeIfNeeded()
    let t = v.fittingSize
    ven.setContentSize(t)
    v.layoutSubtreeIfNeeded()
    let r = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: Int(t.width * k), pixelsHigh: Int(t.height * k), bitsPerSample: 8,
      samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    r.size = t
    v.cacheDisplay(in: v.bounds, to: r)
    let L = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: Int(W * k), pixelsHigh: Int(H * k), bitsPerSample: 8, samplesPerPixel: 4,
      hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    L.size = NSSize(width: W, height: H)
    NSGraphicsContext.saveGraphicsState()
    let g = NSGraphicsContext(bitmapImageRep: L)!
    NSGraphicsContext.current = g
    g.imageInterpolation = .high
    NSColor(red: 0.29, green: 0.25, blue: 0.62, alpha: 1).setFill()
    NSRect(x: 0, y: 0, width: W, height: H).fill()
    NSColor(red: 0.13, green: 0.11, blue: 0.30, alpha: 1).setFill()
    NSRect(x: 0, y: H - 32, width: W, height: 32).fill()
    if abierta {
      NSColor.white.withAlphaComponent(0.22).setFill()
      NSBezierPath(roundedRect: NSRect(x: eme.x - 17, y: H - 28, width: 34, height: 24), xRadius: 6, yRadius: 6).fill()
    }
    NSColor.white.setFill()
    for (j, b) in barrasM.enumerated() {
      NSBezierPath(
        roundedRect: NSRect(x: eme.x - 8.4 + Double(j) * 3.7, y: H - 24 + b.0 * 16, width: 2.6, height: b.1 * 16),
        xRadius: 1.3, yRadius: 1.3
      ).fill()
    }
    let hora = NSAttributedString(
      string: "9:41",
      attributes: [.font: NSFont.systemFont(ofSize: 14, weight: .medium), .foregroundColor: NSColor.white])
    hora.draw(at: NSPoint(x: W - 48, y: H - 25))
    if abierta {
      NSGraphicsContext.saveGraphicsState()
      let caja = NSRect(x: px, y: H - arriba - t.height, width: t.width, height: t.height)
      let f = NSBezierPath(roundedRect: caja, xRadius: 20, yRadius: 20)
      f.addClip()
      r.draw(in: caja)
      NSGraphicsContext.restoreGraphicsState()
    }
    let x = textos.last { s >= $0.0 }!
    let q = NSMutableParagraphStyle()
    q.lineHeightMultiple = 0.92
    NSAttributedString(
      string: x.1,
      attributes: [.font: letra(47, .heavy), .foregroundColor: NSColor.white, .kern: -1.4, .paragraphStyle: q]
    ).draw(in: NSRect(x: 34, y: H - 252, width: px - 44, height: 130))
    NSAttributedString(
      string: x.2,
      attributes: [.font: letra(21, .medium), .foregroundColor: NSColor(red: 0.88, green: 0.87, blue: 1, alpha: 1)]
    ).draw(in: NSRect(x: 36, y: H - 316, width: px - 50, height: 60))
    for z in clics where s >= z && s < z + 0.3 {
      let a = (s - z) / 0.3
      let R = 8 + 18 * a
      NSColor.white.withAlphaComponent(0.75 * (1 - a)).setStroke()
      let o = NSBezierPath(ovalIn: NSRect(x: p.x - R, y: H - p.y - R, width: 2 * R, height: 2 * R))
      o.lineWidth = 3
      o.stroke()
    }
    let f = NSBezierPath()
    for (j, d) in [(0.0, 0.0), (0, 21), (5, 16.5), (8.4, 24.4), (12, 22.8), (8.7, 15.2), (15.4, 15.2)].enumerated() {
      let u = NSPoint(x: p.x + d.0, y: H - p.y - d.1)
      j == 0 ? f.move(to: u) : f.line(to: u)
    }
    f.close()
    f.lineJoinStyle = .round
    f.lineWidth = 3
    NSColor.white.setStroke()
    f.stroke()
    NSColor.black.setFill()
    f.fill()
    g.shouldAntialias = false
    let e = NSBezierPath(rect: NSRect(x: 0, y: 0, width: W, height: H))
    e.appendRoundedRect(NSRect(x: 0, y: 0, width: W, height: H), xRadius: 23, yRadius: 23)
    e.windingRule = .evenOdd
    NSColor(deviceRed: 0, green: 1, blue: 0, alpha: 1).setFill()
    e.fill()  // Esquinas en verde: demo.sh las vuelve transparentes
    NSGraphicsContext.restoreGraphicsState()
    try! L.representation(using: .png, properties: [:])!.write(
      to: URL(fileURLWithPath: carpeta + String(format: "/%04d.png", c)))
  }
  print("ventana", t, "cuadros", Int(dura * fps))
  exit(0)
}
