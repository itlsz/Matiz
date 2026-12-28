// La ventana de Matiz.
import AppKit
import SwiftUI

/// El color más vivo del icono de la app: cada barra lleva el suyo.
func tinte(_ i: NSImage) -> Color {
  let n = 24
  guard
    let b = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: n, pixelsHigh: n, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
      isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
  else { return .cyan }
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: b)
  i.draw(in: NSRect(x: 0, y: 0, width: n, height: n))
  NSGraphicsContext.restoreGraphicsState()
  var c = [Double](repeating: 0, count: 12)
  var H = c
  var S = c
  for x in 0..<n {
    for y in 0..<n {
      guard let p = b.colorAt(x: x, y: y), p.alphaComponent > 0.6 else { continue }
      let s = Double(p.saturationComponent)
      let v = Double(p.brightnessComponent)
      let w = s * s * v
      let k = min(11, Int(p.hueComponent * 12))
      c[k] += w
      H[k] += w * Double(p.hueComponent)
      S[k] += w * s
    }
  }
  let k = c.indices.max { c[$0] < c[$1] }!
  return c[k] < 6
    ? Color(hue: 0.53, saturation: 0.25, brightness: 1)
    : Color(hue: H[k] / c[k], saturation: min(0.85, max(0.55, S[k] / c[k])), brightness: 1)
}
/// La M de Matiz, hecha con barras de ecualizador (inicio y alto de cada una, de 0 a 1).
let barrasM: [(CGFloat, CGFloat)] = [(0, 1), (0.42, 0.46), (0.16, 0.46), (0.42, 0.46), (0, 1)]
func iconoBarra() -> NSImage {
  let i = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
    NSColor.black.setFill()
    for (k, b) in barrasM.enumerated() {
      NSBezierPath(
        roundedRect: NSRect(x: 1.5 + CGFloat(k) * 3.2, y: 2.5 + b.0 * 13, width: 2.2, height: b.1 * 13), xRadius: 1.1,
        yRadius: 1.1
      ).fill()
    }
    return true
  }
  i.isTemplate = true
  i.accessibilityDescription = "Matiz"
  return i
}
struct Rampa: View {
  let f: Ficha
  let m: Mezcla
  @ObservedObject var n: Niveles
  var body: some View {
    GeometryReader { g in
      Canvas { c, s in
        let N = 30
        let hueco = 3.0
        let w = (s.width - hueco * Double(N - 1)) / Double(N)
        let llega = f.vol * n.entrada * Double(N)
        let nivel = n.v[f.id]
        for i in 0..<N {
          let q = Double(i + 1) / Double(N)
          let h = 6 + (s.height - 6) * pow(q, 1.35)
          let r = Path(
            roundedRect: CGRect(x: Double(i) * (w + hueco), y: s.height - h, width: w, height: h), cornerRadius: w / 2)
          let prendida = Double(i) + 0.5 < llega
          let vibra = nivel.map { q <= $0 * f.vol } ?? true
          if f.mudo {
            c.fill(r, with: .color(.white.opacity(nivel != nil && vibra ? 0.34 : 0.13)))
          } else if prendida {
            c.fill(r, with: .color(f.color.opacity(vibra ? 1 : 0.5)))
          } else {
            c.fill(r, with: .color(.white.opacity(0.13)))
          }
        }
      }
      .contentShape(Rectangle()).gesture(
        DragGesture(minimumDistance: 0).onChanged { m.pon(f.id, vol: $0.location.x / g.size.width) })
    }
    .frame(height: 34).accessibilityElement().accessibilityLabel(T("Volumen de \(f.nombre)", "\(f.nombre) volume"))
    .accessibilityValue(f.mudo ? T("En silencio", "Muted") : "\(Int((f.vol * 100).rounded())) %")
    .accessibilityAdjustableAction { m.pon(f.id, vol: min(1, max(0, f.vol + ($0 == .increment ? 0.05 : -0.05)))) }
  }
}
/// «×1,5» o «×1.5», según el idioma.
func etiqueta(_ x: Double) -> String {
  "×" + (x == x.rounded() ? String(Int(x)) : String(x).replacingOccurrences(of: ".", with: T(",", ".")))
}
/// Por dónde suena una app: la salida de la Mac o un aparato conectado.
struct OpcionesSalida: View {
  let f: Ficha
  let m: Mezcla
  var body: some View {
    Picker(
      T("Salida de audio", "Audio output"),
      selection: Binding(get: { f.salida ?? "" }, set: { m.manda(f.id, a: $0.isEmpty ? nil : $0) })
    ) {
      Text(m.comoLaMac).tag("")
      ForEach(m.aparatos, id: \.uid) { Text($0.nombre).tag($0.uid) }
      if let s = f.salida, !m.aparatos.contains(where: { $0.uid == s }) { Text(m.nombre(salida: s)).tag(s) }
    }
  }
}
struct Fila: View {
  let f: Ficha
  let m: Mezcla
  private var simbolo: String {
    f.salida == nil ? m.simboloMac : m.aparatos.first { $0.uid == f.salida }?.simbolo ?? "hifispeaker.fill"
  }
  var body: some View {
    HStack(alignment: .bottom, spacing: 12) {
      Button {
        m.silencia(f.id)
      } label: {
        Image(nsImage: f.icono).resizable().frame(width: 46, height: 46).saturation(f.mudo ? 0 : 1).opacity(
          f.mudo ? 0.55 : 1
        )
        .overlay(alignment: .bottomTrailing) {
          if f.mudo {
            Image(systemName: "speaker.slash.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(.white)
              .frame(width: 21, height: 21).background(Circle().fill(Color(red: 0.93, green: 0.22, blue: 0.33))).offset(
                x: 4, y: 3)
          }
        }
      }.buttonStyle(.plain).help(
        f.mudo
          ? T("Volver a oír \(f.nombre)", "Unmute \(f.nombre)")
          : T("Silenciar \(f.nombre) en esta Mac", "Mute \(f.nombre) on this Mac")
      ).accessibilityLabel(
        f.mudo ? T("Volver a oír \(f.nombre)", "Unmute \(f.nombre)") : T("Silenciar \(f.nombre)", "Mute \(f.nombre)"))
      VStack(alignment: .leading, spacing: 5) {
        HStack(alignment: .firstTextBaseline) {
          Text(f.nombre).font(.system(size: 13, weight: .semibold, design: .rounded)).lineLimit(1).layoutPriority(1)
          if m.variasSalidas || f.salida != nil {
            Menu {
              OpcionesSalida(f: f, m: m).pickerStyle(.inline).labelsHidden()
            } label: {
              HStack(spacing: 4) {
                Image(systemName: simbolo)
                if let s = f.salida { Text(m.nombre(salida: s)).lineLimit(1).truncationMode(.middle) }
              }
              .font(.system(size: 11, weight: .medium, design: .rounded)).foregroundStyle(
                .white.opacity(f.salida == nil ? 0.5 : 0.8)
              ).padding(.horizontal, 7).padding(.vertical, 3).background(Capsule().fill(.white.opacity(0.1)))
              .contentShape(Capsule())
            }.menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden)
              .help(T("Elegir por dónde suena \(f.nombre)", "Choose where \(f.nombre) plays")).accessibilityLabel(
                T("Salida de \(f.nombre)", "\(f.nombre) output")
              ).accessibilityValue(f.salida.map(m.nombre) ?? m.comoLaMac)
          }
          Spacer(minLength: 4)
          if f.refuerzo > 1 && !f.mudo {
            Text(etiqueta(f.refuerzo)).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(.orange)
              .accessibilityLabel(T("Reforzada \(etiqueta(f.refuerzo))", "Boosted \(etiqueta(f.refuerzo))"))
          }
          Text(f.mudo ? T("En silencio", "Muted") : "\(Int((f.vol * 100).rounded()))").font(
            .system(size: f.mudo ? 12 : 17, weight: .bold, design: .rounded).monospacedDigit()
          ).foregroundStyle(f.mudo ? Color.white.opacity(0.6) : f.color)
        }
        Rampa(f: f, m: m, n: m.niveles)
      }
    }
    .contentShape(Rectangle())
    .contextMenu {
      Picker(
        T("Reforzar el volumen", "Boost volume"), selection: Binding(get: { f.refuerzo }, set: { m.refuerza(f.id, $0) })
      ) {
        ForEach(Reglas.refuerzos, id: \.self) { x in Text(x == 1 ? T("Normal", "Normal") : etiqueta(x)).tag(x) }
      }
      if m.aparatos.count > 1 || f.salida != nil { OpcionesSalida(f: f, m: m) }
      if m.tonoEncendido {
        Toggle(T("Sin ecualizador", "No equalizer"), isOn: Binding(get: { f.sinTono }, set: { m.quitaTono(f.id, $0) }))
      }
      Divider()
      Button(T("Devolver al 100 %", "Reset to 100%")) { m.restaura(f.id) }
    }
  }
}
struct Panel: View {
  @ObservedObject var m: Mezcla
  let novedades: Novedades
  var lista: some View { VStack(alignment: .leading, spacing: 18) { ForEach(m.apps) { Fila(f: $0, m: m) } } }
  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        Text(T("Volumen por aplicación", "Volume by app")).font(.system(size: 15, weight: .bold, design: .rounded))
        Spacer()
        Button {
          m.alEncender(!m.inicio)
        } label: {
          Image(systemName: "power").font(.system(size: 12, weight: .heavy)).foregroundStyle(
            m.inicio ? Color(red: 0.05, green: 0.07, blue: 0.16) : .white.opacity(0.65)
          ).frame(width: 26, height: 26).background(
            Circle().fill(m.inicio ? Color(red: 0.36, green: 0.92, blue: 0.75) : .white.opacity(0.12)))
        }.buttonStyle(.plain).help(
          m.inicio
            ? T("Se abre al encender la Mac. Clic para quitarlo", "Opens at login. Click to turn off")
            : T("No se abre al encender la Mac. Clic para activarlo", "Doesn’t open at login. Click to turn on")
        ).accessibilityLabel(T("Abrir al encender la Mac", "Open at login")).accessibilityValue(
          m.inicio ? T("Activado", "On") : T("Desactivado", "Off"))
      }
      LineaNovedades(n: novedades)
      VistaTono(m: m)
      if m.apps.isEmpty {
        Text(T("No hay ninguna app con sonido abierta.", "No apps with sound are open.")).foregroundStyle(
          .white.opacity(0.65)
        ).font(.system(size: 13, design: .rounded))
      }
      // con muchas apps la lista se desplaza en vez de salirse de la pantalla
      let caben = m.tonoAbierto ? 5 : 7
      // 77 por app; los 14 dejan asomar la siguiente
      if m.apps.count > caben { ListaLarga(m: m, alto: Double(caben) * 77 + 14) } else { lista }
      if !m.aviso.isEmpty {
        VStack(alignment: .leading, spacing: 8) {
          Text(m.aviso).font(.system(size: 12, design: .rounded)).foregroundStyle(.orange).fixedSize(
            horizontal: false, vertical: true)
          if let p = m.faltaPermiso {
            Button(T("Abrir Ajustes", "Open Settings")) {
              NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?\(p)")!)
            }.controlSize(.small)
          }
        }
      }
    }.padding(18).frame(width: 340).foregroundStyle(.white)
  }
}
