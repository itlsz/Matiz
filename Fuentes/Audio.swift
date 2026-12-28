// Lecturas y cambios sencillos de Core Audio.
import CoreAudio
import Foundation

func dir(_ s: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
  AudioObjectPropertyAddress(
    mSelector: s, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
}
let sistema = AudioObjectID(kAudioObjectSystemObject)
func numero(_ o: AudioObjectID, _ s: AudioObjectPropertySelector) -> UInt32 {
  var a = dir(s)
  var v: UInt32 = 0
  var n = UInt32(4)
  return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &v) == noErr ? v : 0
}
func texto(_ o: AudioObjectID, _ s: AudioObjectPropertySelector) -> String? {
  var a = dir(s)
  var v: Unmanaged<CFString>?
  var n = UInt32(MemoryLayout<CFString?>.size)
  return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &v) == noErr ? v?.takeRetainedValue() as String? : nil
}
func procesos() -> [AudioObjectID] {
  var a = dir(kAudioHardwarePropertyProcessObjectList)
  var n: UInt32 = 0
  guard AudioObjectGetPropertyDataSize(sistema, &a, 0, nil, &n) == noErr, n > 0 else { return [] }
  var L = [AudioObjectID](repeating: 0, count: Int(n) / 4)
  return AudioObjectGetPropertyData(sistema, &a, 0, nil, &n, &L) == noErr ? Array(L.prefix(Int(n) / 4)) : []
}
/// Frecuencia de un dispositivo. Unos AirPods la cambian al empezar una llamada.
func frecuencia(_ o: AudioObjectID) -> Double {
  var a = dir(kAudioDevicePropertyNominalSampleRate)
  var v: Float64 = 0
  var n = UInt32(MemoryLayout<Float64>.size)
  return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &v) == noErr ? v : 0
}

/// Los bloques de sonido que entrega macOS, leídos con punteros. `UnsafeMutableAudioBufferListPointer` hace lo mismo,
/// pero ya compilado usa llamadas genéricas que pueden reservar memoria, y eso no cabe en el hilo de audio.
@inline(__always) func bloques(_ l: UnsafePointer<AudioBufferList>) -> UnsafeBufferPointer<AudioBuffer> {
  let antes = MemoryLayout<AudioBufferList>.size - MemoryLayout<AudioBuffer>.size
  return UnsafeBufferPointer(
    start: (UnsafeRawPointer(l) + antes).assumingMemoryBound(to: AudioBuffer.self), count: Int(l.pointee.mNumberBuffers)
  )
}
@inline(__always) func calla(_ S: UnsafeBufferPointer<AudioBuffer>) {
  for k in 0..<S.count { if let p = S[k].mData { memset(p, 0, Int(S[k].mDataByteSize)) } }
}

// MARK: - Salidas de audio
/// Lo que el aparato dice ser: un altavoz o no.
private func esParlante(_ o: AudioObjectID) -> Bool {
  var a = AudioObjectPropertyAddress(
    mSelector: kAudioDevicePropertyStreams, mScope: kAudioObjectPropertyScopeOutput,
    mElement: kAudioObjectPropertyElementMain)
  var s: AudioObjectID = 0
  var n = UInt32(4)
  return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &s) == noErr
    && numero(s, kAudioStreamPropertyTerminalType) == kAudioStreamTerminalTypeSpeaker
}
/// Nombre interno de los dispositivos que crea Matiz: no son salidas que alguien pueda elegir.
let prefijoCanal = "io.github.itlsz.matiz."
struct Salida: Equatable {
  let id: AudioObjectID, uid: String, nombre: String
  var simbolo = "hifispeaker.fill", virtual = false  // virtual: un cable por software, no un aparato
  init(id: AudioObjectID, uid: String, nombre: String) {
    self.id = id
    self.uid = uid
    self.nombre = nombre
    if id == 0 { return }
    var a = AudioObjectPropertyAddress(
      mSelector: kAudioDevicePropertyDataSource, mScope: kAudioObjectPropertyScopeOutput,
      mElement: kAudioObjectPropertyElementMain)
    var fuente: UInt32 = 0
    var n = UInt32(4)
    // «hdpn»: el conector de audífonos
    if AudioObjectGetPropertyData(id, &a, 0, nil, &n, &fuente) == noErr, fuente == 0x6864_706e {
      simbolo = "headphones"
    }
    switch numero(id, kAudioDevicePropertyTransportType) {
    case kAudioDeviceTransportTypeBluetooth, kAudioDeviceTransportTypeBluetoothLE:
      simbolo = Reglas.icono(bluetooth: nombre, parlante: esParlante(id))
    case kAudioDeviceTransportTypeHDMI, kAudioDeviceTransportTypeDisplayPort: simbolo = "display"
    case kAudioDeviceTransportTypeVirtual, kAudioDeviceTransportTypeAggregate: virtual = true
    default: break
    }
  }
}
func salidaActual() -> AudioObjectID { AudioObjectID(numero(sistema, kAudioHardwarePropertyDefaultOutputDevice)) }
func salidas() -> [Salida] {
  var a = dir(kAudioHardwarePropertyDevices)
  var n: UInt32 = 0
  guard AudioObjectGetPropertyDataSize(sistema, &a, 0, nil, &n) == noErr, n > 0 else { return [] }
  var L = [AudioObjectID](repeating: 0, count: Int(n) / 4)
  guard AudioObjectGetPropertyData(sistema, &a, 0, nil, &n, &L) == noErr else { return [] }
  return L.prefix(Int(n) / 4).compactMap { (o: AudioObjectID) -> Salida? in
    var p = AudioObjectPropertyAddress(
      mSelector: kAudioDevicePropertyDeviceCanBeDefaultDevice, mScope: kAudioObjectPropertyScopeOutput,
      mElement: kAudioObjectPropertyElementMain)
    var puede: UInt32 = 0
    var t = UInt32(4)
    guard AudioObjectGetPropertyData(o, &p, 0, nil, &t, &puede) == noErr, puede != 0 else { return nil }
    guard let uid = texto(o, kAudioDevicePropertyDeviceUID), !uid.hasPrefix(prefijoCanal),
      let nombre = texto(o, kAudioObjectPropertyName)
    else { return nil }
    return Salida(id: o, uid: uid, nombre: nombre)
  }
}
@discardableResult func elige(salida: AudioObjectID) -> Bool {
  var a = dir(kAudioHardwarePropertyDefaultOutputDevice)
  var v = salida
  return AudioObjectSetPropertyData(sistema, &a, 0, nil, UInt32(MemoryLayout<AudioObjectID>.size), &v) == noErr
}
