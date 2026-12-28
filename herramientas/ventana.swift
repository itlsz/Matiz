// Dibuja la portada y el ecualizador del README con la ventana real de Matiz y datos de muestra. No toca el audio.
// Se usa desde herramientas/ventana.sh, que después une los cuadros de la portada.
import AppKit
import SwiftUI

/// Dónde va cada cosa. En el celular la ventana queda debajo del texto, para que ambos se lean.
struct Medidas {
  let nombre: String
  let lienzo: NSSize
  let ventana: NSPoint
  let texto: NSPoint
  let titulo: CGFloat
  let detalle: CGFloat
}
let fps = 20.0
let duracion = 8.0
let escala = 2.0
let anchoVentana = 340.0

func letra(_ puntos: CGFloat, _ peso: NSFont.Weight) -> NSFont {
  let base = NSFont.systemFont(ofSize: puntos, weight: peso)
  return NSFont(descriptor: base.fontDescriptor.withDesign(.rounded)!, size: puntos)!
}
func color(_ hex: Int) -> NSColor {
  let canal = { (corrimiento: Int) in CGFloat((hex >> corrimiento) & 255) / 255 }
  return NSColor(deviceRed: canal(16), green: canal(8), blue: canal(0), alpha: 1)
}
func lienzo(_ t: NSSize, _ dibuja: () -> Void) -> NSBitmapImageRep {
  let r = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: Int(t.width * escala), pixelsHigh: Int(t.height * escala), bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  r.size = t
  let g = NSGraphicsContext(bitmapImageRep: r)!
  g.imageInterpolation = .high
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = g
  // Todo se mide desde arriba, como en la pantalla.
  g.cgContext.translateBy(x: 0, y: t.height)
  g.cgContext.scaleBy(x: 1, y: -1)
  NSGraphicsContext.current = NSGraphicsContext(cgContext: g.cgContext, flipped: true)
  dibuja()
  NSGraphicsContext.restoreGraphicsState()
  return r
}
func guarda(_ r: NSBitmapImageRep, _ ruta: String) {
  try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ruta))
}

/// La M del icono, en colores o de uno solo.
func dibujaM(en p: NSPoint, alto: CGFloat, colores: [NSColor]) {
  let paso = alto * 0.244
  for (i, barra) in barrasM.enumerated() {
    let caja = NSRect(
      x: p.x + CGFloat(i) * paso, y: p.y + alto * (1 - barra.0 - barra.1), width: paso * 0.75, height: alto * barra.1)
    colores[i % colores.count].setFill()
    NSBezierPath(roundedRect: caja, xRadius: paso * 0.375, yRadius: paso * 0.375).fill()
  }
}
let coloresM = [0x29e0ff, 0x5c9eff, 0xffcc47, 0xcc6bff, 0xff4db8].map(color)

func escribe(_ s: String, en p: NSPoint, _ fuente: NSFont, _ tinta: NSColor = .white, junta: CGFloat = 0) {
  let parrafo = NSMutableParagraphStyle()
  parrafo.lineHeightMultiple = junta == 0 ? 1 : 0.9
  let estilo: [NSAttributedString.Key: Any] = [
    .font: fuente, .foregroundColor: tinta, .kern: junta, .paragraphStyle: parrafo,
  ]
  NSAttributedString(string: s, attributes: estilo).draw(at: p)
}
func dibujaTextos(_ m: Medidas, _ titulo: String, _ detalle: String) {
  escribe(titulo, en: m.texto, letra(m.titulo, .heavy), junta: -m.titulo * 0.03)
  let abajo = m.texto.y + m.titulo * 2.35
  escribe(detalle, en: NSPoint(x: m.texto.x + 1, y: abajo), letra(m.detalle, .medium), color(0xdedbff))
}
func dibujaVentana(_ imagen: NSImage, en p: NSPoint) {
  let caja = NSRect(origin: p, size: imagen.size)
  let borde = NSBezierPath(roundedRect: caja, xRadius: 20, yRadius: 20)
  NSGraphicsContext.saveGraphicsState()
  borde.addClip()
  imagen.draw(in: caja, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
  NSGraphicsContext.restoreGraphicsState()
  NSColor.white.withAlphaComponent(0.16).setStroke()
  borde.lineWidth = 1
  borde.stroke()
}
func dibujaFlecha(en p: NSPoint) {
  let f = NSBezierPath()
  let puntos = [(0.0, 0.0), (0, 21), (5, 16.5), (8.4, 24.4), (12, 22.8), (8.7, 15.2), (15.4, 15.2)]
  f.move(to: p)
  for (x, y) in puntos.dropFirst() { f.line(to: NSPoint(x: p.x + x, y: p.y + y)) }
  f.close()
  f.lineJoinStyle = .round
  f.lineWidth = 3
  NSColor.white.setStroke()
  f.stroke()
  NSColor.black.setFill()
  f.fill()
}

/// Música y llamada empiezan iguales; la música baja, espera y vuelve. El último cuadro enlaza con el primero.
func volumenMusica(_ s: Double) -> Double {
  let bajo = 0.28
  let suave = { (x: Double) in x * x * (3 - 2 * x) }
  switch s {
  case ..<2.6: return bajo
  case ..<3.8: return bajo + (1 - bajo) * suave((s - 2.6) / 1.2)
  case ..<5: return 1
  case ..<6.8: return 1 - (1 - bajo) * suave((s - 5) / 1.8)
  default: return bajo
  }
}
/// El nivel que late en cada barra. Da vueltas completas para que la repetición no se note.
func pulso(_ s: Double, _ a: Double, _ b: Double) -> Double {
  let vuelta = 2 * .pi * s / duracion
  return 0.62 + 0.3 * abs(sin(vuelta * a)) * abs(cos(vuelta * b))
}

@MainActor final class Muestra {
  let mezcla = Mezcla()
  let vista: NSView
  private let marco: NSWindow
  init() {
    let novedades = Novedades()
    mezcla.inicio = true
    mezcla.tonoAbierto = false
    novedades.muestra("")
    let ficha = { (nombre: String, ruta: String, vol: Double) in
      let icono = NSWorkspace.shared.icon(forFile: ruta)
      return Ficha(id: nombre, nombre: nombre, icono: icono, vol: vol, mudo: false, suena: true, color: tinte(icono))
    }
    mezcla.apps = [
      ficha("Spotify", "/Applications/Spotify.app", 0.28),
      ficha("FaceTime", "/System/Applications/FaceTime.app", 1),
      ficha("Safari", "/System/Cryptexes/App/System/Applications/Safari.app", 0.64),
    ]
    let fondo = LinearGradient(
      colors: [Color(red: 0.13, green: 0.12, blue: 0.30), Color(red: 0.05, green: 0.06, blue: 0.14)],
      startPoint: .top, endPoint: .bottom)
    vista = NSHostingView(rootView: Panel(m: mezcla, novedades: novedades).background(fondo))
    marco = NSWindow(
      contentRect: NSRect(origin: .zero, size: vista.fittingSize), styleMask: .borderless, backing: .buffered,
      defer: false)
    marco.appearance = NSAppearance(named: .darkAqua)
    marco.contentView = vista
  }
  func imagen(_ s: Double) -> NSImage {
    mezcla.apps[0].vol = volumenMusica(s)
    mezcla.niveles.v = ["Spotify": pulso(s, 9, 2), "FaceTime": pulso(s, 7, 3), "Safari": pulso(s, 5, 4)]
    RunLoop.main.run(until: Date().addingTimeInterval(0.012))
    vista.layoutSubtreeIfNeeded()
    marco.setContentSize(vista.fittingSize)
    vista.layoutSubtreeIfNeeded()
    let r = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: Int(vista.bounds.width * escala),
      pixelsHigh: Int(vista.bounds.height * escala), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
      isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    r.size = vista.bounds.size
    vista.cacheDisplay(in: vista.bounds, to: r)
    let imagen = NSImage(size: r.size)
    imagen.addRepresentation(r)
    return imagen
  }
}

func portada(_ m: Medidas, _ ventana: NSImage, _ s: Double) -> NSBitmapImageRep {
  lienzo(m.lienzo) {
    let todo = NSRect(origin: .zero, size: m.lienzo)
    let barra = 32.0
    color(0x5546c8).setFill()
    todo.fill()
    color(0x40359a).setFill()
    NSRect(x: 0, y: 0, width: m.lienzo.width, height: barra).fill()
    let eme = NSPoint(x: m.ventana.x + anchoVentana / 2, y: barra / 2)
    NSColor.white.withAlphaComponent(0.22).setFill()
    NSBezierPath(roundedRect: NSRect(x: eme.x - 17, y: 4, width: 34, height: 24), xRadius: 6, yRadius: 6).fill()
    dibujaM(en: NSPoint(x: eme.x - 9, y: 8), alto: 16, colores: [.white])
    escribe("9:41", en: NSPoint(x: m.lienzo.width - 48, y: 7), .systemFont(ofSize: 14, weight: .medium))

    dibujaM(en: NSPoint(x: m.texto.x + 1, y: m.texto.y - 42), alto: 26, colores: coloresM)
    escribe("Matiz", en: NSPoint(x: m.texto.x + 42, y: m.texto.y - 45), letra(27, .heavy), junta: -0.6)
    dibujaTextos(
      m, T("Baja la música.\nNo la llamada.", "Less music.\nSame call."),
      T("Un volumen para cada app,\ndesde la barra de menú.", "A volume for every app,\nright in your menu bar."))
    dibujaVentana(ventana, en: m.ventana)
    dibujaFlecha(en: NSPoint(x: m.ventana.x + 76 + 246 * volumenMusica(s), y: m.ventana.y + 176))

    // Las esquinas van en verde y sin suavizar: ventana.sh las vuelve transparentes.
    NSGraphicsContext.current!.shouldAntialias = false
    let esquinas = NSBezierPath(rect: todo)
    esquinas.appendRoundedRect(todo, xRadius: 22, yRadius: 22)
    esquinas.windingRule = .evenOdd
    color(0x00ff00).setFill()
    esquinas.fill()
  }
}
func ecualizador(_ m: Medidas, _ ventana: NSImage) -> NSBitmapImageRep {
  lienzo(m.lienzo) {
    let todo = NSRect(origin: .zero, size: m.lienzo)
    NSBezierPath(roundedRect: todo, xRadius: 22, yRadius: 22).addClip()
    NSGradient(starting: color(0x2a2468), ending: color(0x0d0d26))!.draw(in: todo, angle: 90)
    dibujaTextos(
      m, T("Tu sonido,\nen cinco barras", "Your sound,\nin five bars"),
      T("Muévelas a tu gusto\no elige un sonido listo.", "Move them to your taste\nor pick a ready-made sound."))
    dibujaVentana(ventana, en: m.ventana)
  }
}

MainActor.assumeIsolated {
  let carpeta = CommandLine.arguments[1]
  NSApplication.shared.setActivationPolicy(.prohibited)

  let muestra = Muestra()
  let portadas = [
    Medidas(
      nombre: "portada", lienzo: NSSize(width: 760, height: 424), ventana: NSPoint(x: 394, y: 42),
      texto: NSPoint(x: 34, y: 146), titulo: 47, detalle: 22),
    Medidas(
      nombre: "portada-celular", lienzo: NSSize(width: 380, height: 632), ventana: NSPoint(x: 20, y: 258),
      texto: NSPoint(x: 24, y: 96), titulo: 43, detalle: 20.5),
  ]
  for m in portadas {
    try! FileManager.default.createDirectory(atPath: "\(carpeta)/\(m.nombre)", withIntermediateDirectories: true)
  }
  for cuadro in 0..<Int(duracion * fps) {
    let s = Double(cuadro) / fps
    let ventana = muestra.imagen(s)
    for m in portadas {
      guarda(portada(m, ventana, s), carpeta + String(format: "/%@/%04d.png", m.nombre, cuadro))
    }
  }

  let abierta = NSImage(contentsOfFile: carpeta + "/abierta.png")!
  abierta.size = NSSize(width: anchoVentana, height: anchoVentana * abierta.size.height / abierta.size.width)
  let tonos = [
    Medidas(
      nombre: "ecualizador", lienzo: NSSize(width: 760, height: 412), ventana: NSPoint(x: 390, y: 36),
      texto: NSPoint(x: 34, y: 118), titulo: 46, detalle: 22),
    Medidas(
      nombre: "ecualizador-celular", lienzo: NSSize(width: 380, height: 580), ventana: NSPoint(x: 20, y: 204),
      texto: NSPoint(x: 24, y: 28), titulo: 42, detalle: 20.5),
  ]
  for m in tonos { guarda(ecualizador(m, abierta), "\(carpeta)/\(m.nombre).png") }
}
