// La consola: una capturadora de video conectada que suena por la salida de la Mac.
import AppKit
import CoreAudio

/// Las capturadoras de video conectadas: traen el sonido de una consola. Se distinguen de un micrófono por su entrada
/// digital.
struct Captura { let id: String, objeto: AudioObjectID }
func capturas() -> [Captura] {
  func lista(_ o: AudioObjectID, _ s: AudioObjectPropertySelector, _ e: AudioObjectPropertyScope) -> [AudioObjectID] {
    var a = dir(s)
    var n: UInt32 = 0
    a.mScope = e
    guard AudioObjectGetPropertyDataSize(o, &a, 0, nil, &n) == noErr, n > 0 else { return [] }
    var L = [AudioObjectID](repeating: 0, count: Int(n) / 4)
    return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &L) == noErr ? L : []
  }
  return lista(sistema, kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal).compactMap { d in
    guard numero(d, kAudioDevicePropertyTransportType) == kAudioDeviceTransportTypeUSB,
      let u = texto(d, kAudioDevicePropertyDeviceUID),
      lista(d, kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput).contains(where: {
        [kAudioStreamTerminalTypeDigitalAudioInterface, kAudioStreamTerminalTypeHDMI].contains(
          numero($0, kAudioStreamPropertyTerminalType))
      })
    else { return nil }
    return Captura(id: deCaptura + u, objeto: d)
  }
}
func iconoConsola() -> NSImage {
  NSImage(size: NSSize(width: 92, height: 92), flipped: false) { r in
    NSGradient(
      starting: NSColor(red: 0.36, green: 0.80, blue: 0.30, alpha: 1),
      ending: NSColor(red: 0.07, green: 0.47, blue: 0.12, alpha: 1))!.draw(
        in: NSBezierPath(roundedRect: r.insetBy(dx: 8, dy: 8), xRadius: 17, yRadius: 17), angle: -90)
    if let s = NSImage(systemSymbolName: "gamecontroller.fill", accessibilityDescription: nil)?.withSymbolConfiguration(
      .init(pointSize: 34, weight: .semibold).applying(.init(paletteColors: [.white])))
    {
      s.draw(
        in: NSRect(
          x: r.midX - s.size.width / 2, y: r.midY - s.size.height / 2, width: s.size.width, height: s.size.height))
    }
    return true
  }
}

/// Pasa sonido entre dos aparatos con relojes distintos: guarda lo justo y ajusta la velocidad sin que se note.
/// Escribe un hilo de audio y lee otro. La lectura va siempre un bloque por detrás, así que no hacen falta bloqueos.
final class Puente {
  private let N = 16384, d: UnsafeMutablePointer<Float>, w: UnsafeMutablePointer<Int>
  private var r = 0.0, media = 0.0, lista = false, desde = 0, margen = 64.0
  private(set) var saltos = 0
  let razon: Double, bloque: Int
  init(entra: Double, sale: Double, bloque: Int) {
    razon = entra / sale
    self.bloque = bloque
    d = .allocate(capacity: N * 2)
    d.initialize(repeating: 0, count: N * 2)
    w = .allocate(capacity: 1)
    w.pointee = 0
  }
  deinit {
    d.deallocate()
    w.deallocate()
  }
  func mete(_ n: Int, _ f: (Int) -> (Float, Float)) {
    let k = w.pointee
    for i in 0..<n {
      let j = ((k + i) & (N - 1)) * 2
      let x = f(i)
      d[j] = x.0
      d[j + 1] = x.1
    }
    w.pointee = k + n
  }
  func saca(_ n: Int, _ f: (Int, Float, Float) -> Void) {
    let k = w.pointee
    let meta = Double(n) * razon + Double(bloque) + margen
    var hay = Double(k) - r
    // un bloque llegó tarde o un aparato se detuvo: más margen
    if lista, hay < Double(n) * razon * 1.004 + 4 || hay > meta * 3 {
      lista = false
      desde = k
      saltos += 1
      margen = min(1024, margen + 96)
    }
    // silencio hasta tener sonido nuevo
    if !lista {
      guard Double(k - desde) > meta + 4 else { return }
      r = Double(k) - meta
      hay = meta
      media = meta
      lista = true
    }
    media += (hay - media) * 0.01
    let paso = razon * (1 + min(0.003, max(-0.003, (media - meta) / 240_000)))
    for i in 0..<n {
      let e = Int(r)
      let x = Float(r - Double(e))
      var s: (Float, Float) = (0, 0)
      for c in 0..<2 {  // curva entre cuatro muestras: conserva los agudos mejor que una recta
        let a = d[((e - 1) & (N - 1)) * 2 + c]
        let b = d[(e & (N - 1)) * 2 + c]
        let g = d[((e + 1) & (N - 1)) * 2 + c]
        let h = d[((e + 2) & (N - 1)) * 2 + c]
        let v = b + 0.5 * x * (g - a + x * (2 * a - 5 * b + 4 * g - h + x * (3 * (b - g) + h - a)))
        if c == 0 { s.0 = v } else { s.1 = v }
      }
      f(i, s.0, s.1)
      r += paso
    }
  }
}
/// Hace sonar una capturadora por la salida de la Mac. OBS la sigue recibiendo igual: solo se escucha una copia.
final class CanalCaptura: Canal {
  private var ent = AudioObjectID(0), sal = AudioObjectID(0), ioE: AudioDeviceIOProcID?, ioS: AudioDeviceIOProcID?
  private(set) var puente: Puente?
  init(clave: String, captura: AudioObjectID, ganancia: Float, curva: Curva, salida: Salida, hz hzS: Double) {
    super.init(clave: clave, ganancia: ganancia, curva: curva, salida: salida.uid, hz: hzS)
    ent = captura
    sal = salida.id
    let hzE = frecuencia(captura)
    // bloques cortos, menos retraso; solo cuenta para Matiz
    for o in [ent, sal] {
      var a = dir(kAudioDevicePropertyBufferFrameSize)
      var v: UInt32 = 256
      AudioObjectSetPropertyData(o, &a, 0, nil, 4, &v)
    }
    guard hzE > 0, hzS > 0 else {
      error = "hz"
      return
    }
    let p = Puente(entra: hzE, sale: hzS, bloque: Int(numero(ent, kAudioDevicePropertyBufferFrameSize)))
    let g = gan
    let f = filtro
    let frenos = limitador
    puente = p
    var e = AudioDeviceCreateIOProcIDWithBlock(&ioE, ent, nil) { _, E, _, _, _ in
      let b = E.pointee.mBuffers
      let c = Int(b.mNumberChannels)
      guard c > 0, let x = b.mData?.assumingMemoryBound(to: Float.self) else { return }
      var pico: Float = 0
      p.mete(Int(b.mDataByteSize) / (4 * c)) { i in
        let l = x[i * c]
        let r = c > 1 ? x[i * c + 1] : l
        pico = max(pico, abs(l), abs(r))
        return (l, r)
      }
      g[2] = max(g[2], pico)
      g[3] = max(g[3], pico)
    }
    if e != noErr {
      error = "entrada \(e)"
      return
    }
    e = AudioDeviceCreateIOProcIDWithBlock(&ioS, sal, nil) { _, _, _, S, _ in
      let S = bloques(S)
      calla(S)
      guard S.count > 0 else { return }
      let s = S[0]
      guard let q = s.mData?.assumingMemoryBound(to: Float.self) else { return }
      let c = Int(s.mNumberChannels)
      let otro = c == 1 && S.count > 1 ? S[1].mData?.assumingMemoryBound(to: Float.self) : nil
      var a = g[1]
      let meta = g[0]
      f.empieza()
      let filtra = f.activo
      p.saca(Int(s.mDataByteSize) / (4 * max(c, 1))) { i, l, r in
        if i & 15 == 0 { f.acerca() }
        a += (meta - a) * 0.002
        let t = f.pasa(l, r)
        let (l, r) = frenos.pasa(t.0 * a, t.1 * a, frena: filtra || a > 1)
        if c >= 2 {
          q[i * c] = l
          q[i * c + 1] = r
        } else if let x = otro {
          q[i] = l
          x[i] = r
        } else {
          q[i] = (l + r) * 0.5
        }
      }
      f.acaba()
      g[1] = a
      g[4] = 1
    }
    if e != noErr {
      error = "salida \(e)"
      return
    }
    e = AudioDeviceStart(ent, ioE)
    if e == noErr { e = AudioDeviceStart(sal, ioS) }
    if e != noErr { error = "inicio \(e)" }
  }
  deinit {
    for (o, i) in [(ent, ioE), (sal, ioS)] {
      if let i {
        AudioDeviceStop(o, i)
        AudioDeviceDestroyIOProcID(o, i)
      }
    }
  }
}
