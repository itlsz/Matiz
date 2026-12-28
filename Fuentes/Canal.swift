// Los canales: lo que suena a través de Matiz.
import CoreAudio
import Foundation

class Canal {
  let clave: String, salida: String, hz: Double, filtro: Filtro, limitador: Limitador
  // 0 deseada, 1 actual, 2 pico recibido, 3 nivel para dibujar, 4 ya funciona
  let gan = UnsafeMutablePointer<Float>.allocate(capacity: 5)
  var error: String?
  /// Si `releva` a otro canal, empieza en silencio y espera su turno, para que entre sin golpe.
  init(clave: String, ganancia: Float, curva: Curva, releva: Bool = false, salida: String, hz: Double) {
    self.clave = clave
    self.salida = salida
    self.hz = hz
    filtro = Filtro(curva)
    limitador = Limitador(hz: hz)
    deseada = ganancia
    aguarda = releva
    gan[0] = releva ? 0 : ganancia
    gan[1] = gan[0]
    gan[2] = 0
    gan[3] = 0
    gan[4] = 0
  }
  private var deseada: Float
  /// Mientras releva a otro canal espera en silencio y recuerda la ganancia que le toca.
  var aguarda: Bool { didSet { if !aguarda { gan[0] = deseada } } }
  func pide(_ g: Float) {
    deseada = g
    if !aguarda { gan[0] = g }
  }
  func cierra() {}
  deinit { gan.deallocate() }
}
/// Silencia la salida original de una app y la vuelve a sonar con otra ganancia, otro tono o por otra salida.
final class CanalApp: Canal {
  private var tap = AudioObjectID(0), agr = AudioObjectID(0), io: AudioDeviceIOProcID?
  private(set) var ids: [AudioObjectID], descansando = false
  /// Desde macOS 26, si la app reinicia su audio vuelve sola al canal: en silencio no se oye ni un instante.
  static let vuelveSola: Bool = {
    if #available(macOS 26, *) { return true }
    return false
  }()
  init(
    clave: String, ids: [AudioObjectID], ganancia: Float, curva: Curva, releva: Bool = false, salida: String, hz: Double
  ) {
    self.ids = ids
    super.init(clave: clave, ganancia: ganancia, curva: curva, releva: releva, salida: salida, hz: hz)
    let d = CATapDescription(stereoMixdownOfProcesses: ids)
    d.uuid = UUID()
    d.name = "Matiz"
    d.isPrivate = true
    d.muteBehavior = .mutedWhenTapped  // silencio = volumen 0 por la misma vía: así OBS recibe siempre la música igual
    #if compiler(>=6.2)
      if #available(macOS 26, *) { d.isProcessRestoreEnabled = true }
    #endif
    var e = AudioHardwareCreateProcessTap(d, &tap)
    if e != noErr {
      error = "tap \(e)"
      return
    }
    let conf: [String: Any] = [
      kAudioAggregateDeviceNameKey: "Matiz", kAudioAggregateDeviceUIDKey: prefijoCanal + UUID().uuidString,
      kAudioAggregateDeviceMainSubDeviceKey: salida, kAudioAggregateDeviceIsPrivateKey: true,
      kAudioAggregateDeviceIsStackedKey: false, kAudioAggregateDeviceTapAutoStartKey: true,
      kAudioAggregateDeviceSubDeviceListKey: [[kAudioSubDeviceUIDKey: salida]],
      kAudioAggregateDeviceTapListKey: [
        [kAudioSubTapUIDKey: d.uuid.uuidString, kAudioSubTapDriftCompensationKey: true]
      ],
    ]
    e = AudioHardwareCreateAggregateDevice(conf as CFDictionary, &agr)
    if e != noErr {
      error = "salida \(e)"
      cierra()
      return
    }
    let g = gan
    let f = filtro
    let frenos = limitador
    e = AudioDeviceCreateIOProcIDWithBlock(&io, agr, nil) { _, ent, _, sal, _ in
      let E = bloques(ent)
      let S = bloques(sal)
      calla(S)
      // la app viene siempre en la última entrada; las anteriores serían el micrófono de la consola y no se tocan
      guard E.count > 0, S.count > 0 else { return }
      let o = E[E.count - 1]
      let s = S[0]
      guard o.mNumberChannels == 2, let op = o.mData?.assumingMemoryBound(to: Float.self),
        let sp = s.mData?.assumingMemoryBound(to: Float.self)
      else { return }
      let c = Int(s.mNumberChannels)
      let n = min(Int(o.mDataByteSize) / 8, Int(s.mDataByteSize) / (4 * max(c, 1)))
      let otro = c == 1 && S.count > 1 ? S[1].mData?.assumingMemoryBound(to: Float.self) : nil
      var a = g[1]
      var pico: Float = 0
      let q = g[0]
      f.empieza()
      let filtra = f.activo
      for i in 0..<n {
        if i & 15 == 0 { f.acerca() }
        a += (q - a) * 0.002
        let x0 = op[i * 2]
        let y0 = op[i * 2 + 1]
        pico = max(pico, abs(x0), abs(y0))
        let t = f.pasa(x0, y0)
        let (l, r) = frenos.pasa(t.0 * a, t.1 * a, frena: filtra || a > 1)
        if c >= 2 {
          sp[i * c] = l
          sp[i * c + 1] = r
        } else if let x = otro {
          sp[i] = l
          x[i] = r
        } else {
          sp[i] = (l + r) * 0.5
        }
      }
      f.acaba()
      g[1] = a
      g[2] = max(g[2], pico)
      g[3] = max(g[3], pico)
      g[4] = 1
    }
    if e != noErr {
      error = "mezcla \(e)"
      cierra()
      return
    }
    e = AudioDeviceStart(agr, io)
    if e != noErr {
      error = "inicio \(e)"
      cierra()
    }
  }
  /// Cambia algo del canal sin rehacerlo, para que el sonido no se corte.
  private func ajusta(_ f: (CATapDescription) -> Void) -> Bool {
    var a = dir(kAudioTapPropertyDescription)
    var v: Unmanaged<CATapDescription>?
    var n = UInt32(MemoryLayout<CATapDescription?>.size)
    guard tap != 0, AudioObjectGetPropertyData(tap, &a, 0, nil, &n, &v) == noErr, let d = v?.takeRetainedValue() else {
      return false
    }
    f(d)
    var nueva = Unmanaged.passUnretained(d)
    return withExtendedLifetime(d) { AudioObjectSetPropertyData(tap, &a, 0, nil, n, &nueva) == noErr }
  }
  func cambia(ids n: [AudioObjectID]) -> Bool {
    guard ajusta({ $0.__processes = n.map { NSNumber(value: $0) } }) else { return false }
    ids = n
    return true
  }
  /// Un canal en marcha no deja que la Mac se duerma sola. Al descansar queda armado: macOS lo pone en marcha cuando
  /// la app vuelve a sonar.
  func descansa(_ si: Bool) {
    guard si != descansando, agr != 0, let io else { return }
    descansando = si
    if !si {
      _ = ajusta { $0.muteBehavior = .mutedWhenTapped }
      return
    }
    if gan[0] == 0 { _ = ajusta { $0.muteBehavior = .muted } }  // en silencio, ni el primer instante se escapa
    AudioDeviceStop(agr, io)
    let e = AudioDeviceStart(agr, io)
    if e != noErr { error = "inicio \(e)" }
  }
  override func cierra() {
    if agr != 0 {
      if let io {
        AudioDeviceStop(agr, io)
        AudioDeviceDestroyIOProcID(agr, io)
      }
      AudioHardwareDestroyAggregateDevice(agr)
      agr = 0
      io = nil
    }
    if tap != 0 {
      AudioHardwareDestroyProcessTap(tap)
      tap = 0
    }
  }
  deinit { cierra() }
}
/// Mide cuánto suena una app que no pasa por Matiz, para dibujarlo. No la silencia ni la cambia, y solo existe con la
/// ventana abierta.
final class Oido {
  let ids: [AudioObjectID], nivel = UnsafeMutablePointer<Float>.allocate(capacity: 1)
  private var tap = AudioObjectID(0), agr = AudioObjectID(0), io: AudioDeviceIOProcID?
  private(set) var sirve = false
  init(ids: [AudioObjectID]) {
    self.ids = ids
    nivel[0] = 0
    let d = CATapDescription(stereoMixdownOfProcesses: ids)
    d.uuid = UUID()
    d.name = "Matiz"
    d.isPrivate = true
    d.muteBehavior = .unmuted
    guard AudioHardwareCreateProcessTap(d, &tap) == noErr else { return }
    let conf: [String: Any] = [
      kAudioAggregateDeviceNameKey: "Matiz", kAudioAggregateDeviceUIDKey: prefijoCanal + UUID().uuidString,
      kAudioAggregateDeviceIsPrivateKey: true, kAudioAggregateDeviceTapAutoStartKey: true,
      kAudioAggregateDeviceTapListKey: [[kAudioSubTapUIDKey: d.uuid.uuidString]],
    ]
    guard AudioHardwareCreateAggregateDevice(conf as CFDictionary, &agr) == noErr else { return }
    let g = nivel
    guard
      AudioDeviceCreateIOProcIDWithBlock(
        &io, agr, nil,
        { _, ent, _, _, _ in
          let E = bloques(ent)
          guard E.count > 0, let p = E[E.count - 1].mData?.assumingMemoryBound(to: Float.self) else { return }
          var pico = g[0]
          for i in 0..<Int(E[E.count - 1].mDataByteSize) / 4 { pico = max(pico, abs(p[i])) }
          g[0] = pico
        }) == noErr
    else { return }
    sirve = AudioDeviceStart(agr, io) == noErr
  }
  deinit {
    if agr != 0 {
      if let io {
        AudioDeviceStop(agr, io)
        AudioDeviceDestroyIOProcID(agr, io)
      }
      AudioHardwareDestroyAggregateDevice(agr)
    }
    if tap != 0 { AudioHardwareDestroyProcessTap(tap) }
    nivel.deallocate()
  }
}
