// Comprueba las decisiones de Reglas.swift. Uso: ./probar.sh
import Foundation

var fallas = 0
func espera(_ ok: Bool, _ que: String) {
  print(ok ? "  bien  \(que)" : "  MAL   \(que)")
  if !ok { fallas += 1 }
}
func casi(_ a: Float, _ b: Float) -> Bool { abs(a - b) < 0.0001 }

espera(Reglas.ganancia(vol: 1, refuerzo: 1, mudo: false) == 1, "al 100 % no cambia el sonido")
espera(casi(Reglas.ganancia(vol: 0.5, refuerzo: 1, mudo: false), 0.25), "media barra es un cuarto de ganancia")
espera(Reglas.ganancia(vol: 1, refuerzo: 2, mudo: true) == 0, "el silencio gana al refuerzo")
espera(Reglas.ganancia(vol: 3, refuerzo: 9, mudo: false) == 2, "la ganancia nunca pasa de 2")
espera(Reglas.ganancia(vol: -1, refuerzo: 1, mudo: false) == 0, "un volumen negativo es silencio")

espera(!Reglas.necesitaCanal(vol: 1, refuerzo: 1, mudo: false, fija: false), "una app al 100 % no se interviene")
espera(Reglas.necesitaCanal(vol: 1, refuerzo: 1.5, mudo: false, fija: false), "una app reforzada sí")
espera(Reglas.necesitaCanal(vol: 1, refuerzo: 1, mudo: false, fija: true), "Spotify con OBS también")

// Limitador
/// Pasa sonido por el limitador y devuelve lo que sale.
func limita(_ L: Limitador, _ x: [Float], frena: Bool = true) -> [Float] { x.map { L.pasa($0, $0, frena: frena).0 } }
func nota(_ hz: Double, _ alto: Double, _ n: Int = 96000) -> [Float] {
  (0..<n).map { Float(alto * sin(2 * .pi * hz * Double($0) / 48000)) }
}
/// Cuánto se deforma una nota: lo que suena en sus múltiplos, en porcentaje.
func deforma(_ y: [Float], _ hz: Double) -> Double {
  let n = 48000
  let z = y.suffix(n)
  func m(_ f: Double) -> Double {
    var a = 0.0
    var b = 0.0
    for (i, v) in z.enumerated() {
      let w = 2 * .pi * f * Double(i) / 48000
      a += Double(v) * cos(w)
      b += Double(v) * sin(w)
    }
    return hypot(a, b)
  }
  return 100 * (2...12).map { pow(m(hz * Double($0)), 2) }.reduce(0, +).squareRoot() / m(hz)
}
let espacio = Limitador(hz: 48000)
let retraso = espacio.retraso
let suave = nota(440, 0.9, 4800)
let salio = limita(espacio, suave)
espera(
  Array(salio.dropFirst(retraso)) == Array(suave.dropLast(retraso)) && retraso < 250,
  "por debajo del tope el sonido sale idéntico, unos 5 ms después")
let libre = limita(Limitador(hz: 48000), nota(440, 1), frena: false)
espera(abs(libre.max()! - 1) < 0.0001, "sin ecualizador ni refuerzo el limitador no toca nada")
var golpes = nota(60, 0.4)
for i in stride(from: 5000, to: golpes.count, by: 7001) { for j in 0..<40 { golpes[i + j] = j % 2 == 0 ? 3 : -3 } }
espera(
  [44100.0, 48000, 96000, 192000].allSatisfy { hz in limita(Limitador(hz: hz), golpes).allSatisfy { abs($0) <= 0.9501 }
  }, "ningún pico pasa del tope, ni un golpe repentino")
espera(
  [50.0, 100, 1000].allSatisfy { deforma(limita(Limitador(hz: 48000), nota($0, 2)), $0) < 1 },
  "una nota al doble del tope baja sin deformarse")
let golpeado = Limitador(hz: 48000)
_ = limita(golpeado, [.nan, .infinity, 9])
_ = limita(golpeado, [Float](repeating: 0, count: 144000))
let despues = limita(golpeado, suave)
espera(
  Array(despues.dropFirst(retraso)) == Array(suave.dropLast(retraso)),
  "un dato roto o un golpe no dejan rastro a los tres segundos")

espera(
  Reglas.reintento(fallos: 1) == 2 && Reglas.reintento(fallos: 3) == 8 && Reglas.reintento(fallos: 50) == 60,
  "los reintentos se espacian hasta 60 s")

espera(
  !Reglas.faltaPermiso(.concedido, recibio: false, revisionesEnSilencio: 99),
  "con permiso, una app en pausa no da aviso")
espera(!Reglas.faltaPermiso(.desconocido, recibio: true, revisionesEnSilencio: 99), "si ya llegó sonido, no da aviso")
espera(Reglas.faltaPermiso(.negado, recibio: false, revisionesEnSilencio: 0), "sin permiso avisa enseguida")
espera(
  Reglas.faltaPermiso(.desconocido, recibio: false, revisionesEnSilencio: 5),
  "si no se puede saber, avisa tras 5 revisiones")

espera(
  Reglas.clave("vol", "com.spotify.client") == "vol.com.spotify.client", "se conservan los volúmenes de la versión 1.2")
espera(
  Reglas.esAjuste("vol.a") && Reglas.esAjuste("mudo.a") && !Reglas.esAjuste("volumenDeOtro")
    && !Reglas.esAjuste("inicioPuesto"), "devolver todo al 100 % solo borra ajustes de volumen")
espera(
  !Reglas.seBorra("mudo.captura:Elgato") && Reglas.seBorra("vol.captura:Elgato")
    && Reglas.seBorra("mudo.com.spotify.client"), "devolver todo al 100 % no apaga la consola")
espera(
  Reglas.descansa(callada: 90, sinTocar: 90) && !Reglas.descansa(callada: 5, sinTocar: 900)
    && !Reglas.descansa(callada: 900, sinTocar: 5), "un canal solo descansa si la app calla y nadie usa la Mac")

// Aviso de versiones nuevas
let pagina = "https://github.com/itlsz/Matiz/releases/tag/"
espera(
  Reglas.versionNueva(pagina + "v1.10", instalada: "1.9") == "1.10"
    && Reglas.versionNueva(pagina + "v2.0", instalada: "1.5.3") == "2.0",
  "una versión mayor se avisa, y la 1.10 va después de la 1.9")
espera(
  Reglas.versionNueva(pagina + "v1.5", instalada: "1.5") == nil
    && Reglas.versionNueva(pagina + "v1.5", instalada: "1.5.0") == nil
    && Reglas.versionNueva(pagina + "v1.4", instalada: "1.5") == nil, "la misma o una anterior, no")
espera(
  [
    "https://github.com/itlsz/Matiz/releases", "https://otro.com/itlsz/Matiz/releases/tag/v9",
    "http://github.com/itlsz/Matiz/releases/tag/v9", pagina + "v9-beta", pagina + "v", pagina + "v9..1", "",
  ].allSatisfy { Reglas.versionNueva($0, instalada: "1.5") == nil }, "una respuesta rara se ignora")
let ahora = Date()
espera(
  Reglas.tocaMirar(acepto: true, ultima: nil, ahora: ahora)
    && Reglas.tocaMirar(acepto: true, ultima: ahora.addingTimeInterval(-90_000), ahora: ahora)
    && !Reglas.tocaMirar(acepto: true, ultima: ahora.addingTimeInterval(-3600), ahora: ahora), "se mira una vez al día")
espera(
  !Reglas.tocaMirar(acepto: false, ultima: nil, ahora: ahora)
    && !Reglas.tocaMirar(acepto: nil, ultima: nil, ahora: ahora), "sin permiso nunca se conecta")
espera(
  Reglas.tocaMirar(acepto: true, ultima: ahora.addingTimeInterval(500_000), ahora: ahora),
  "si el reloj de la Mac cambió, no se queda sin mirar")
espera(!Reglas.seBorra("avisos") && !Reglas.seBorra("versionVista"), "devolver todo al 100 % no toca el aviso")

// Ecualizador y salida de cada app
espera(
  Reglas.necesitaCanal(vol: 1, refuerzo: 1, mudo: false, fija: false, tono: true)
    && Reglas.necesitaCanal(vol: 1, refuerzo: 1, mudo: false, fija: false, otraSalida: true),
  "el ecualizador y otra salida necesitan canal")
espera(
  Reglas.descansa(callada: 90, sinTocar: 0, soloTono: true)
    && !Reglas.descansa(callada: 5, sinTocar: 900, soloTono: true),
  "un canal que solo ecualiza descansa al minuto de silencio")
espera(
  Reglas.enLlamada(desdeMicrofono: 3) && !Reglas.enLlamada(desdeMicrofono: 30)
    && !Reglas.enLlamada(desdeMicrofono: nil), "un navegador con el micrófono abierto cuenta como llamada")
espera(
  !Reglas.seBorra("tono.a") && !Reglas.seBorra("salida.a") && !Reglas.seBorra("sintono.a"),
  "devolver todo al 100 % no toca el ecualizador ni las salidas")

espera(Tono.curva(Tono.normal, hz: 48000) == .plana, "en Normal el sonido pasa intacto")
let formas =
  Tono.sonidos.map(\.barras) + [
    [6, 6, 6, 6, 6], [12, 12, 12, 12, 12], [-12, -12, -12, -12, -12], [6, -6, 6, -6, 6], [0, 0, 12, 0, 0],
  ]
var fiel = true
var tope = true
var firme = true
for hz in [44100.0, 48000, 96000, 192000] {
  for b in formas {
    let c = Tono.curva(b, hz: hz)
    let baja = 20 * log10(c.previa)
    for i in 0..<5 where abs(Tono.sube(c.k, en: Tono.centros[i], hz: hz) - b[i]) > 0.1 { fiel = false }
    for i in 0...300 where Tono.sube(c.k, en: 20 * pow(1000, Double(i) / 300), hz: hz) + baja > Tono.margen + 0.05 {
      tope = false
    }
    if c.previa > 1 { tope = false }
    for i in 0..<5 where abs(c.k[i * 5 + 4]) >= 1 || abs(c.k[i * 5 + 3]) >= 1 + c.k[i * 5 + 4] { firme = false }
  }
}
espera(fiel, "el sonido coincide con las barras, con menos de 0,1 dB de diferencia")
espera(tope, "ninguna frecuencia sube más de lo que el limitador puede frenar bien")
espera(firme, "los filtros son estables")
func cambio(_ b: [Double]) -> Double {
  let c = Tono.curva(b, hz: 48000)
  return Tono.volumen(c.k, hz: 48000) + 20 * log10(c.previa)
}
espera(Tono.sonidos.allSatisfy { abs(cambio($0.barras)) < 1.6 }, "encender el ecualizador no baja el volumen")
espera(cambio([-12, -12, -12, -12, -12]) < -10, "bajar todas las barras sí baja el volumen")
let baja = Tono.curva([12, 12, 12, 12, 12], hz: 16000)
espera(
  baja.k.allSatisfy(\.isFinite) && Array(baja.k[20...]) == [1, 0, 0, 0, 0]
    && Tono.curva([1, 2, 3, 4, 5], hz: 0) == .plana,
  "con unos audífonos en modo llamada solo actúan las barras posibles")

espera(
  Reglas.icono(bluetooth: "MEGABOOM 3", parlante: false) == "hifispeaker.fill"
    && Reglas.icono(bluetooth: "Beats Pill", parlante: false) == "hifispeaker.fill"
    && Reglas.icono(bluetooth: "Sony", parlante: true) == "hifispeaker.fill",
  "un altavoz Bluetooth sale con icono de altavoz")
espera(
  Reglas.icono(bluetooth: "AirPods Pro", parlante: true) == "headphones"
    && Reglas.icono(bluetooth: "WH-1000XM5", parlante: false) == "headphones",
  "unos audífonos Bluetooth, con el de audífonos")

let musica = Sonido()
espera(
  musica.pasa(1).nombre == "voz" && musica.pasa(-1).nombre == "normal" && musica.pasa(-2).nombre == "graves",
  "las flechas dan la vuelta a los sonidos")
let mio = musica.mueve(0, a: 9)
espera(mio.nombre == Sonido.propio && mio.barras == [9, 2, -1, 1, 3.5], "mover una barra parte del sonido actual")
espera(
  mio.pasa(1).pasa(-1) == mio && mio.mueve(0, a: 99).barras[0] == 12 && mio.mueve(0, a: 0.2).barras[0] == 0,
  "tu sonido se conserva, no pasa de 12 y se pega al cero")
espera(
  Sonido(guardado: mio.guardado) == mio && Sonido(guardado: ["sonido": "otro"]) == nil
    && Sonido(guardado: ["sonido": "propio", "barras": [1.0]]) == nil && Sonido(guardado: 3) == nil,
  "se guarda y se lee; lo que no se entiende se ignora")

/// Pasa una nota por el filtro y mide cuánto cambia, en decibelios. `mitad` se ejecuta a medio camino.
func mide(_ f: Filtro, _ hz: Double, _ nota: Double, _ mitad: () -> Void = {}) -> (cambio: Double, salto: Double) {
  var e = 0.0
  var s = 0.0
  var salto = 0.0
  var antes = 0.0
  let bloque = 512
  let N = 188
  for b in 0..<N {
    if b == N / 2 { mitad() }
    f.empieza()
    for i in 0..<bloque {
      if i & 15 == 0 { f.acerca() }
      let x = 0.25 * sin(2 * .pi * nota * Double(b * bloque + i) / hz)
      let y = Double(f.pasa(Float(x), Float(x)).0)
      if b > N * 3 / 4 {
        e += x * x
        s += y * y
      }
      salto = max(salto, abs(y - antes))
      antes = y
    }
    f.acaba()
  }
  return (10 * log10(s / e), salto)
}
let graves = Tono.curva([8.5, 3.5, 0, 0, 0], hz: 48000)
let esperado = Tono.sube(graves.k, en: 70, hz: 48000) + 20 * log10(graves.previa)
espera(abs(mide(Filtro(graves), 48000, 70).cambio - esperado) < 0.1, "el filtro hace lo que dice la curva")
let quieto = Filtro(.plana)
quieto.empieza()
let par = quieto.pasa(0.123, -0.9)
espera(!quieto.activo && par.0 == 0.123 && par.1 == -0.9, "sin ecualizador, cada muestra sale idéntica")
let vivo = Filtro(.plana)
let r = mide(vivo, 48000, 70) { vivo.pon(graves) }
espera(abs(r.cambio - esperado) < 0.1 && r.salto < 0.01, "al cambiar de sonido llega a la curva nueva sin un salto")
vivo.empieza()
_ = vivo.pasa(.nan, .infinity)
vivo.acaba()
vivo.empieza()
for _ in 0..<64 { _ = vivo.pasa(0, 0) }
let tras = vivo.pasa(0.1, 0.1)
espera(tras.0.isFinite && tras.1.isFinite, "un dato roto no deja el filtro mudo")

print(fallas == 0 ? "Todo bien." : "\(fallas) comprobaciones fallaron.")
exit(fallas == 0 ? 0 : 1)
