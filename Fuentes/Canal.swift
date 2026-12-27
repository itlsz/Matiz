// Los canales: lo que suena a través de Matiz.
import CoreAudio
import Foundation

class Canal {
  let clave: String; let gan = UnsafeMutablePointer<Float>.allocate(capacity: 5)   // 0 deseada, 1 actual, 2 pico recibido, 3 nivel para dibujar, 4 ya funciona
  var error: String?
  /// `desde` es la ganancia inicial: 0 cuando releva a otro canal, para que entre sin golpe.
  init(clave: String, ganancia: Float, desde: Float) { self.clave = clave; gan[0] = ganancia; gan[1] = desde; gan[2] = 0; gan[3] = 0; gan[4] = 0 }
  func cierra() {}
  deinit { gan.deallocate() }
}
/// Silencia la salida original de una app y la vuelve a sonar con otra ganancia.
final class CanalApp: Canal {
  private var tap = AudioObjectID(0), agr = AudioObjectID(0), io: AudioDeviceIOProcID?
  init(clave: String, ids: [AudioObjectID], ganancia: Float, desde: Float, salida: String) {
    super.init(clave: clave, ganancia: ganancia, desde: desde)
    let d = CATapDescription(stereoMixdownOfProcesses: ids); d.uuid = UUID(); d.name = "Matiz"; d.isPrivate = true
    d.muteBehavior = .mutedWhenTapped   // silencio = volumen 0 por la misma vía: así OBS recibe siempre la música igual
    var e = AudioHardwareCreateProcessTap(d, &tap); if e != noErr { error = "tap \(e)"; return }
    let conf: [String: Any] = [kAudioAggregateDeviceNameKey: "Matiz", kAudioAggregateDeviceUIDKey: prefijoCanal + UUID().uuidString,
      kAudioAggregateDeviceMainSubDeviceKey: salida, kAudioAggregateDeviceIsPrivateKey: true, kAudioAggregateDeviceIsStackedKey: false, kAudioAggregateDeviceTapAutoStartKey: true,
      kAudioAggregateDeviceSubDeviceListKey: [[kAudioSubDeviceUIDKey: salida]],
      kAudioAggregateDeviceTapListKey: [[kAudioSubTapUIDKey: d.uuid.uuidString, kAudioSubTapDriftCompensationKey: true]]]
    e = AudioHardwareCreateAggregateDevice(conf as CFDictionary, &agr); if e != noErr { error = "salida \(e)"; cierra(); return }
    let g = gan
    e = AudioDeviceCreateIOProcIDWithBlock(&io, agr, nil) { _, ent, _, sal, _ in
      let E = UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: ent)), S = UnsafeMutableAudioBufferListPointer(sal)
      for b in S { if let p = b.mData { memset(p, 0, Int(b.mDataByteSize)) } }
      // la app viene siempre en la última entrada; las anteriores serían el micrófono de la consola y no se tocan
      guard let o = E.last, o.mNumberChannels == 2, let op = o.mData?.assumingMemoryBound(to: Float.self), let s = S.first, let sp = s.mData?.assumingMemoryBound(to: Float.self) else { return }
      let c = Int(s.mNumberChannels), n = min(Int(o.mDataByteSize) / 8, Int(s.mDataByteSize) / (4 * max(c, 1))); let otro = c == 1 && S.count > 1 ? S[1].mData?.assumingMemoryBound(to: Float.self) : nil
      var a = g[1], pico: Float = 0; let q = g[0]
      for i in 0..<n {
        a += (q - a) * 0.002; let x0 = op[i * 2], y0 = op[i * 2 + 1]; pico = max(pico, abs(x0), abs(y0))
        let l = a > 1 ? Reglas.limita(x0 * a) : x0 * a, r = a > 1 ? Reglas.limita(y0 * a) : y0 * a
        if c >= 2 { sp[i * c] = l; sp[i * c + 1] = r } else if let x = otro { sp[i] = l; x[i] = r } else { sp[i] = (l + r) * 0.5 }
      }
      g[1] = a; g[2] = max(g[2], pico); g[3] = max(g[3], pico); g[4] = 1
    }
    if e != noErr { error = "mezcla \(e)"; cierra(); return }
    e = AudioDeviceStart(agr, io); if e != noErr { error = "inicio \(e)"; cierra() }
  }
  override func cierra() {
    if agr != 0 { if let io { AudioDeviceStop(agr, io); AudioDeviceDestroyIOProcID(agr, io) }; AudioHardwareDestroyAggregateDevice(agr); agr = 0; io = nil }
    if tap != 0 { AudioHardwareDestroyProcessTap(tap); tap = 0 }
  }
  deinit { cierra() }
}
