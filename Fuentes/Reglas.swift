// Las decisiones de Matiz que no dependen de macOS. Se comprueban con ./probar.sh
import Foundation

enum EstadoPermiso: Int32 { case concedido, negado, sinPreguntar, desconocido }

/// Así empieza el identificador de una capturadora de video.
let deCaptura = "captura:"

enum Reglas {
  static let refuerzos = [1.0, 1.5, 2.0]

  /// El cuadrado de la barra hace que el cambio se perciba parejo.
  static func ganancia(vol: Double, refuerzo: Double, mudo: Bool) -> Float {
    if mudo { return 0 }
    let v = min(1, max(0, vol))
    let f = min(2, max(1, refuerzo))
    return Float(v * v * f)
  }
  /// Una app al 100 %, sin refuerzo, sin ecualizador y por la salida de la Mac suena como siempre: no se interviene.
  static func necesitaCanal(
    vol: Double, refuerzo: Double, mudo: Bool, fija: Bool, tono: Bool = false, otraSalida: Bool = false
  ) -> Bool {
    mudo || fija || tono || otraSalida || vol < 0.995 || refuerzo > 1
  }
  /// Segundos hasta volver a intentar un canal que falló: 2, 4, 8… y como mucho 60.
  static func reintento(fallos: Int) -> TimeInterval { min(60, pow(2, Double(max(1, min(fallos, 6))))) }
  /// Un canal descansa cuando su app lleva un minuto callada y nadie usa la Mac: así puede dormirse sola.
  /// Si el canal solo está por el ecualizador, no hace falta esperar a que nadie la use: al volver no hay un volumen
  /// que proteger.
  static func descansa(callada: TimeInterval, sinTocar: TimeInterval, soloTono: Bool = false) -> Bool {
    callada >= 60 && (soloTono || sinTocar >= 60)
  }
  /// El ecualizador se aparta de un navegador mientras usa el micrófono, y unos segundos más por si la página lo
  /// suelta y lo vuelve a tomar.
  static func enLlamada(desdeMicrofono s: TimeInterval?) -> Bool { s.map { $0 < 10 } ?? false }
  /// Sin permiso macOS entrega silencio, pero una app en pausa también. Solo se avisa cuando no hay otra explicación.
  static func faltaPermiso(_ e: EstadoPermiso, recibio: Bool, revisionesEnSilencio: Int) -> Bool {
    if recibio || e == .concedido { return false }
    return e == .negado || revisionesEnSilencio >= 5
  }
  /// Dónde se guarda cada ajuste: las mismas claves desde la versión 1.0.
  static func clave(_ campo: String, _ id: String) -> String { "\(campo).\(id)" }
  /// Lo que borra «Devolver todo al 100 %». Una consola encendida o callada se queda como estaba.
  static func seBorra(_ clave: String) -> Bool { esAjuste(clave) && !clave.hasPrefix("mudo." + deCaptura) }
  /// macOS no siempre distingue unos audífonos Bluetooth de un altavoz: si el nombre lo dice, manda el nombre.
  static func icono(bluetooth nombre: String, parlante: Bool) -> String {
    let n = nombre.lowercased()
    func dice(_ L: [String]) -> Bool { L.contains { n.contains($0) } }
    if dice([
      "pods", "buds", "phone", "headset", "earfun", "audífono", "auricular", "beats fit", "beats solo", "beats studio",
    ]) {
      return "headphones"
    }
    return parlante
      || dice([
        "boom", "speaker", "altavoz", "parlante", "bocina", "soundbar", "barra de sonido", "soundlink", "jbl flip",
        "jbl charge", "jbl go", "jbl xtreme", "homepod", "beats pill", "echo", "stanmore", "emberton", "acton",
      ]) ? "hifispeaker.fill" : "headphones"
  }
  /// La versión de la página a la que lleva GitHub, solo si es posterior a la instalada. Lo que no se entienda se
  /// ignora.
  static func versionNueva(_ pagina: String, instalada: String) -> String? {
    let antes = "https://github.com/itlsz/matiz/releases/tag/v"
    guard pagina.lowercased().hasPrefix(antes) else { return nil }
    let v = String(pagina.dropFirst(antes.count))
    func partes(_ s: String) -> [Int]? {
      let p = s.split(separator: ".", omittingEmptySubsequences: false).map { Int($0) ?? -1 }
      return p.count <= 4 && p.allSatisfy({ $0 >= 0 }) ? p + Array(repeating: 0, count: 4 - p.count) : nil
    }
    guard let a = partes(v), let b = partes(instalada) else { return nil }
    return b.lexicographicallyPrecedes(a) ? v : nil
  }
  /// Se mira una vez al día, y solo si la persona lo aceptó.
  static func tocaMirar(acepto: Bool?, ultima: Date?, ahora: Date) -> Bool {
    acepto == true && (ultima.map { abs(ahora.timeIntervalSince($0)) >= 86_400 } ?? true)
  }
  static func esAjuste(_ clave: String) -> Bool { ["vol", "mudo", "refuerzo"].contains { clave.hasPrefix($0 + ".") } }
}

// MARK: - Ecualizador

/// Cinco filtros listos para el hilo de audio y lo que baja el conjunto para que suene igual de fuerte que sin
/// ecualizar.
struct Curva: Equatable {
  static let plana = Curva()
  var k: [Double] = (0..<25).map { $0 % 5 == 0 ? 1 : 0 }, previa = 1.0
}
/// Lo elegido para una salida: un sonido listo o las barras de cada quien.
struct Sonido: Equatable {
  static let propio = "propio"
  var nombre = "musica", propias: [Double]?
  var barras: [Double] {
    nombre == Self.propio ? propias ?? Tono.normal : Tono.sonidos.first { $0.id == nombre }?.barras ?? Tono.normal
  }
  /// Pasa al sonido anterior o al siguiente. «A tu gusto» solo está si alguna vez se movió una barra.
  func pasa(_ n: Int) -> Sonido {
    let L = Tono.sonidos.map(\.id) + (propias == nil ? [] : [Self.propio])
    let i = L.firstIndex(of: nombre) ?? 0
    return Sonido(nombre: L[((i + n) % L.count + L.count) % L.count], propias: propias)
  }
  /// Mover una barra parte de lo que se oye y lo guarda como propio.
  func mueve(_ i: Int, a v: Double) -> Sonido {
    var b = barras
    b[i] = Tono.ajusta(v)
    return Sonido(nombre: Self.propio, propias: b)
  }
  var guardado: [String: Any] {
    var d: [String: Any] = ["sonido": nombre]
    if let propias { d["barras"] = propias }
    return d
  }
  init(nombre: String = "musica", propias: [Double]? = nil) {
    self.nombre = nombre
    self.propias = propias
  }
  /// Lo guardado puede venir de otra versión: lo que no se entienda se ignora.
  init?(guardado: Any?) {
    guard let d = guardado as? [String: Any], let n = d["sonido"] as? String else { return nil }
    propias = (d["barras"] as? [Double]).flatMap {
      $0.count == 5 && $0.allSatisfy(\.isFinite) ? $0.map(Tono.ajusta) : nil
    }
    guard Tono.sonidos.contains(where: { $0.id == n }) || (n == Self.propio && propias != nil) else { return nil }
    nombre = n
  }
}
enum Tono {
  static let normal = [0.0, 0, 0, 0, 0], tope = 12.0
  /// Dónde actúa cada barra: graves, cuerpo, voces, claridad y brillo.
  static let centros = [70.0, 250, 1000, 3500, 11000]
  static let sonidos: [(id: String, barras: [Double])] = [
    ("normal", normal), ("musica", [4, 2, -1, 1, 3.5]), ("voz", [-7, -2, 2, 4.5, 0.5]),
    ("peliculas", [4.5, 1, 1, 2.5, 3]), ("juego", [1.5, -1, 0.5, 4, 3]), ("graves", [8.5, 3.5, 0, 0, 0]),
  ]
  /// Entre −12 y 12 dB. Cerca de cero se queda en cero, para poder volver a la M exacta.
  static func ajusta(_ v: Double) -> Double { abs(v) < 0.4 ? 0 : min(tope, max(-tope, v)) }

  /// Filtros de la guía pública de Robert Bristow-Johnson: estantes en los extremos y picos en el centro.
  static func filtro(_ i: Int, _ g: Double, hz: Double) -> [Double] {
    let A = pow(10, g / 40)
    if i > 0 && i < 4 {
      let w = 2 * .pi * centros[i] / hz
      let c = cos(w)
      let a = sin(w) / 1.6
      let q = 1 + a / A
      return [(1 + a * A) / q, -2 * c / q, (1 - a * A) / q, -2 * c / q, (1 - a / A) / q]
    }
    let s = i == 0 ? 1.0 : -1.0
    let w = 2 * .pi * (i == 0 ? 120 : 7500) / hz
    let c = s * cos(w)
    let r = 2 * A.squareRoot() * sin(w) / 2 * ((A + 1 / A) * (1 / 0.9 - 1) + 2).squareRoot()
    let q = (A + 1) + (A - 1) * c + r
    return [
      A * ((A + 1) - (A - 1) * c + r) / q, s * 2 * A * ((A - 1) - (A + 1) * c) / q, A * ((A + 1) - (A - 1) * c - r) / q,
      -2 * s * ((A - 1) + (A + 1) * c) / q, ((A + 1) + (A - 1) * c - r) / q,
    ]
  }
  /// Cuánto sube o baja una frecuencia, en decibelios.
  static func sube(_ k: [Double], en f: Double, hz: Double) -> Double {
    let w = 2 * .pi * f / hz
    let a = cos(w)
    let b = sin(w)
    let c = cos(2 * w)
    let d = sin(2 * w)
    var t = 0.0
    for i in stride(from: 0, to: k.count, by: 5) {
      let n = pow(k[i] + k[i + 1] * a + k[i + 2] * c, 2) + pow(k[i + 1] * b + k[i + 2] * d, 2)
      let m = pow(1 + k[i + 3] * a + k[i + 4] * c, 2) + pow(k[i + 3] * b + k[i + 4] * d, 2)
      t += 10 * log10(max(1e-12, n) / max(1e-12, m))
    }
    return t
  }
  /// Lo más que una frecuencia puede salir por encima de como entró: de ahí en adelante, frenar los picos se notaría.
  static let margen = 6.0
  /// Cuánto pesa cada frecuencia en el volumen que se percibe, con la norma ITU-R BS.1770.
  private static let oido: [(f: Double, peso: Double)] = (0...120).map { i in
    let f = 40 * pow(400, Double(i) / 120)
    let k = [
      1.53512485958697, -2.69169618940638, 1.19839281085285, -1.69065929318241, 0.73248077421585, 1, -2, 1,
      -1.99004745483398, 0.99007225036621,
    ]
    return (f, pow(10, sube(k, en: f, hz: 48000) / 10))
  }
  /// Cuánto cambia el volumen que se percibe con esos filtros, en decibelios, para un sonido con de todo un poco.
  static func volumen(_ k: [Double], hz: Double) -> Double {
    let L = oido.filter { $0.f < hz * 0.45 }
    let antes = L.reduce(0) { $0 + $1.peso }
    return 10 * log10(L.reduce(0) { $0 + $1.peso * pow(10, sube(k, en: $1.f, hz: hz) / 10) } / antes)
  }
  /// Cada filtro empuja a sus vecinos: se corrigen las ganancias hasta que el sonido coincide con las barras.
  static func curva(_ barras: [Double], hz: Double) -> Curva {
    let alto = hz * 0.45
    guard barras.count == 5, barras != normal, alto > 300 else { return .plana }
    let usa = centros.map { $0 < alto }  // unos audífonos en modo llamada no llegan a los agudos
    var g = zip(barras, usa).map { $1 ? $0 : 0 }
    var k: [Double] = []
    func arma() { k = (0..<5).flatMap { usa[$0] ? filtro($0, g[$0], hz: hz) : [1, 0, 0, 0, 0] } }
    arma()
    for _ in 0..<60 {
      let falta = (0..<5).map { usa[$0] ? barras[$0] - sube(k, en: centros[$0], hz: hz) : 0 }
      if falta.allSatisfy({ abs($0) < 0.005 }) { break }
      for i in 0..<5 { g[i] = min(24, max(-24, g[i] + 0.6 * falta[i])) }
      arma()
    }
    let maximo = min(20_000, alto)
    let pico = (0...200).map { sube(k, en: 20 * pow(maximo / 20, Double($0) / 200), hz: hz) }.max() ?? 0
    // el conjunto baja solo lo que la curva suba el volumen; los picos los frena el limitador
    return Curva(k: k, previa: pow(10, min(0, -volumen(k, hz: hz), margen - pico) / 20))
  }
}
