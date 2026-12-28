// El ecualizador en la ventana: cinco barras que forman la M.
import SwiftUI

private let menta = Color(red: 0.36, green: 0.92, blue: 0.75)
private func letra(_ z: CGFloat, _ w: Font.Weight = .medium) -> Font { .system(size: z, weight: w, design: .rounded) }

func titulo(sonido n: String) -> String {
  switch n {
  case "musica": return T("Música", "Music")
  case "voz": return T("Voz", "Voice")
  case "peliculas": return T("Películas", "Movies")
  case "juego": return T("Juego", "Gaming")
  case "graves": return T("Más graves", "More bass")
  case Sonido.propio: return T("A tu gusto", "Your own")
  default: return T("Normal", "Normal")
  }
}
/// Una barra de la M. Arrastrarla la sube o la baja; la sombra marca su lugar en «Normal».
private struct BarraTono: View {
  let i: Int, v: Double, m: Mezcla
  private let inicio = State<Double?>(initialValue: nil)  // sin @State: así compila también sin Xcode completo
  private var desde: Double? {
    get { inicio.wrappedValue }
    nonmutating set { inicio.wrappedValue = newValue }
  }
  init(i: Int, v: Double, m: Mezcla) {
    self.i = i
    self.v = v
    self.m = m
  }
  static let colores = [
    Color(red: 1, green: 0.48, blue: 0.35), Color(red: 1, green: 0.75, blue: 0.29),
    Color(red: 0.38, green: 0.87, blue: 0.56), Color(red: 0.30, green: 0.76, blue: 0.92),
    Color(red: 0.61, green: 0.55, blue: 1),
  ]
  static let alto = 92.0, porDecibelio = 2.7, aire = 33.0
  var nombre: String {
    [T("Graves", "Bass"), T("Cuerpo", "Body"), T("Voces", "Vocals"), T("Claridad", "Clarity"), T("Brillo", "Treble")][i]
  }
  var decibelios: String { v == 0 ? "0" : (v > 0 ? "+" : "−") + String(format: "%.0f", abs(v)) }
  var body: some View {
    let b = barrasM[i]
    let h = b.1 * Self.alto
    let y = Self.aire + (1 - b.0 - b.1) * Self.alto
    VStack(spacing: 6) {
      ZStack(alignment: .top) {
        Capsule().fill(.white.opacity(0.1)).frame(width: 34, height: h).offset(y: y)
        Capsule().fill(Self.colores[i]).frame(width: 34, height: h).offset(y: y - v * Self.porDecibelio)
      }.frame(
        maxWidth: .infinity, minHeight: Self.alto + Self.aire * 2, maxHeight: Self.alto + Self.aire * 2, alignment: .top
      )
      Text(desde == nil ? nombre : decibelios + " dB").font(letra(11).monospacedDigit()).foregroundStyle(
        .white.opacity(0.75)
      ).lineLimit(1)
    }
    .contentShape(Rectangle())
    .gesture(
      DragGesture(minimumDistance: 2).onChanged {
        let d = desde ?? v
        if desde == nil { desde = d }
        m.mueveBarra(i, a: d - $0.translation.height / Self.porDecibelio)
      }.onEnded { _ in desde = nil }
    )
    .focusable(interactions: .activate)
    .onKeyPress(.upArrow) {
      m.mueveBarra(i, a: v + 1)
      return .handled
    }
    .onKeyPress(.downArrow) {
      m.mueveBarra(i, a: v - 1)
      return .handled
    }
    .accessibilityElement().accessibilityLabel(nombre).accessibilityValue(decibelios + " dB")
    .accessibilityAdjustableAction { m.mueveBarra(i, a: v + ($0 == .increment ? 1 : -1)) }
  }
}
/// El de macOS se pone gris cuando su app no está al frente, y Matiz nunca lo está.
private struct Interruptor: ToggleStyle {
  func makeBody(configuration c: Configuration) -> some View {
    Button {
      c.isOn.toggle()
    } label: {
      Capsule().fill(c.isOn ? menta : .white.opacity(0.16)).frame(width: 38, height: 22)
        .overlay(alignment: c.isOn ? .trailing : .leading) { Circle().fill(.white).padding(2) }.animation(
          .easeOut(duration: 0.15), value: c.isOn
        ).contentShape(Capsule())
    }.buttonStyle(.plain).accessibilityRepresentation { Toggle(isOn: c.$isOn) { c.label } }
  }
}
struct VistaTono: View {
  @ObservedObject var m: Mezcla
  var body: some View {
    VStack(spacing: 10) {
      HStack(spacing: 8) {
        Button {
          m.tonoAbierto.toggle()
        } label: {
          HStack(spacing: 7) {
            Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold)).rotationEffect(
              .degrees(m.tonoAbierto ? 90 : 0)
            ).foregroundStyle(.white.opacity(0.6))
            Text(T("Ecualizador", "Equalizer")).font(letra(13, .semibold))
            if m.tonoEncendido {
              Text(titulo(sonido: m.tono.nombre)).font(letra(12)).foregroundStyle(.white.opacity(0.65)).lineLimit(1)
            }
            Spacer(minLength: 0)
          }.contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(T("Ecualizador", "Equalizer")).accessibilityValue(
          m.tonoEncendido ? titulo(sonido: m.tono.nombre) : T("Apagado", "Off")
        ).accessibilityHint(
          m.tonoAbierto ? T("Cierra las barras", "Closes the bars") : T("Abre las barras", "Opens the bars"))
        Toggle(
          T("Encender el ecualizador", "Turn on the equalizer"),
          isOn: Binding(get: { m.tonoEncendido }, set: { m.enciendeTono($0) })
        ).toggleStyle(Interruptor())
      }
      if m.tonoAbierto { barras }
    }
    .padding(.horizontal, 12).padding(.vertical, 10).background(
      RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.white.opacity(0.07)))
  }
  private var barras: some View {
    VStack(spacing: 10) {
      HStack(spacing: 0) { ForEach(0..<5, id: \.self) { BarraTono(i: $0, v: m.tono.barras[$0], m: m) } }
        .saturation(m.tonoEncendido ? 1 : 0).opacity(m.tonoEncendido ? 1 : 0.5)
      HStack {
        flecha("chevron.left", -1, T("Sonido anterior", "Previous sound"))
        Spacer()
        Text(titulo(sonido: m.tono.nombre)).font(letra(14, .semibold))
        Spacer()
        flecha("chevron.right", 1, T("Sonido siguiente", "Next sound"))
      }
      // qué salida se ajusta: solo importa si hay más de una
      if m.enUso.count > 1 || m.variasSalidas {
        Divider().overlay(.white.opacity(0.12))
        HStack {
          if m.enUso.count > 1 {
            Menu {
              Picker("", selection: Binding(get: { m.tonoSalida.uid }, set: { m.ajustaTono(de: $0) })) {
                ForEach(m.enUso, id: \.uid) { Text($0.nombre).tag($0.uid) }
              }.pickerStyle(.inline).labelsHidden()
            } label: {
              para
            }
            .menuStyle(.borderlessButton).fixedSize(horizontal: false, vertical: true).accessibilityLabel(
              T("Salida que se ajusta", "Output being adjusted")
            ).accessibilityValue(m.tonoSalida.nombre)
          } else {
            para
          }
          Spacer(minLength: 0)
        }
      }
    }
  }
  private var para: some View {
    Label {
      Text(T("Para \(m.tonoSalida.nombre)", "For \(m.tonoSalida.nombre)")).lineLimit(1).truncationMode(.middle)
    } icon: {
      Image(systemName: m.tonoSalida.simbolo)
    }.font(letra(12)).foregroundStyle(.white.opacity(0.7))
  }
  private func flecha(_ s: String, _ n: Int, _ que: String) -> some View {
    Button {
      m.pasaSonido(n)
    } label: {
      Image(systemName: s).font(.system(size: 11, weight: .bold)).frame(width: 34, height: 25).background(
        Capsule().fill(.white.opacity(0.12))
      ).contentShape(Capsule())
    }.buttonStyle(.plain).help(que).accessibilityLabel(que)
  }
}
