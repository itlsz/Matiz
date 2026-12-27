// Matiz: volumen y silencio por aplicación, solo para lo que se oye en esta Mac.
// No graba ni envía audio. Si se cierra o falla, macOS devuelve el sonido normal a cada app.
import AppKit
import SwiftUI
import CoreAudio
import ServiceManagement
import UniformTypeIdentifiers
import AVFoundation

let ent = ProcessInfo.processInfo.environment
setvbuf(stdout, nil, _IOLBF, 0)
/// Texto en español o en inglés, según el idioma de la Mac.
let enEspanol = (ent["IDIOMA"] ?? Locale.preferredLanguages.first ?? "en").hasPrefix("es")
func T(_ es: String, _ en: String) -> String { enEspanol ? es : en }

// MARK: - Lecturas de Core Audio
func dir(_ s: AudioObjectPropertySelector) -> AudioObjectPropertyAddress { AudioObjectPropertyAddress(mSelector: s, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain) }
let sistema = AudioObjectID(kAudioObjectSystemObject)
func numero(_ o: AudioObjectID, _ s: AudioObjectPropertySelector) -> UInt32 { var a = dir(s), v: UInt32 = 0, n = UInt32(4); return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &v) == noErr ? v : 0 }
func texto(_ o: AudioObjectID, _ s: AudioObjectPropertySelector) -> String? {
  var a = dir(s), v: Unmanaged<CFString>?, n = UInt32(MemoryLayout<CFString?>.size)
  return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &v) == noErr ? v?.takeRetainedValue() as String? : nil
}
func procesos() -> [AudioObjectID] {
  var a = dir(kAudioHardwarePropertyProcessObjectList), n: UInt32 = 0
  guard AudioObjectGetPropertyDataSize(sistema, &a, 0, nil, &n) == noErr, n > 0 else { return [] }
  var L = [AudioObjectID](repeating: 0, count: Int(n) / 4)
  return AudioObjectGetPropertyData(sistema, &a, 0, nil, &n, &L) == noErr ? Array(L.prefix(Int(n) / 4)) : []
}
/// macOS sabe qué app pidió cada proceso ayudante (Safari, por ejemplo, suena desde uno del sistema).
let responsable = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "responsibility_get_pid_responsible_for_pid").map { unsafeBitCast($0, to: (@convention(c) (pid_t) -> pid_t).self) }
/// Servicios del sistema que suenan en nombre de una app sin decir de cuál.
let servicios = ["/usr/libexec/avconferenced": "/System/Applications/FaceTime.app"]
func rutaDe(_ pid: pid_t) -> String? { var b = [CChar](repeating: 0, count: 4096); return pid > 0 && proc_pidpath(pid, &b, 4096) > 0 ? String(cString: b) : nil }
struct Origen { let id: String, nombre: String, icono: NSImage }
/// Lo que suena sin una app detrás: avisos, voces y otros servicios de macOS.
let delSistema = "sistema"
func deApp(_ url: URL) -> Origen? {
  guard url.path.hasSuffix(".app"), FileManager.default.fileExists(atPath: url.path) else { return nil }
  // las apps de iPhone y algunos juegos no traen identificador a la vista: sirve su ruta
  return Origen(id: Bundle(url: url)?.bundleIdentifier ?? url.path, nombre: FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: ""), icono: NSWorkspace.shared.icon(forFile: url.path))
}
/// La app a la que pertenece un proceso con audio. Siempre devuelve algo: ningún sonido queda fuera de la lista.
func origen(_ pid: pid_t, _ objeto: AudioObjectID = 0) -> Origen {
  // la app más externa: los navegadores suenan desde ayudantes que viven dentro de ella
  func fuera(_ r: String) -> Origen? { r.range(of: ".app/").flatMap { deApp(URL(fileURLWithPath: String(r[..<$0.lowerBound]) + ".app")) } }
  // macOS conoce la app aunque corra desde una copia temporal (OBS y Chrome lo hacen para poder actualizarse)
  func conocida(_ p: pid_t) -> Origen? { NSRunningApplication(processIdentifier: p)?.bundleURL.flatMap(deApp) }
  let r = rutaDe(pid) ?? "", interno = ["/System/Library/CoreServices/", "/System/Library/PrivateFrameworks/"]
  let macOS = { Origen(id: delSistema, nombre: T("Sonidos de macOS", "macOS sounds"), icono: NSImage(named: NSImage.computerName) ?? NSImage()) }
  // el Centro de control y similares son piezas de macOS, no apps que alguien abra
  if interno.contains(where: r.hasPrefix), r != "/System/Library/CoreServices/Finder.app/Contents/MacOS/Finder" { return macOS() }
  if let o = fuera(r) ?? servicios[r].flatMap({ deApp(URL(fileURLWithPath: $0)) }) ?? conocida(pid) { return o }
  if let p = responsable?(pid), p > 0, p != pid, let o = rutaDe(p).flatMap(fuera) ?? conocida(p) { return o }
  if r.isEmpty, objeto != 0, let b = texto(objeto, kAudioProcessPropertyBundleID), let u = NSWorkspace.shared.urlForApplication(withBundleIdentifier: b), let o = deApp(u) { return o }
  if r.isEmpty || ["/System/", "/usr/libexec/", "/usr/sbin/", "/sbin/"].contains(where: r.hasPrefix) { return macOS() }
  // un programa suelto, como un juego en Java
  return Origen(id: r, nombre: NSRunningApplication(processIdentifier: pid)?.localizedName ?? URL(fileURLWithPath: r).lastPathComponent, icono: NSWorkspace.shared.icon(forFile: r))
}
/// Los navegadores instalados: apps que abren tanto enlaces como páginas web.
func navegadores() -> Set<String> {
  func ids(_ u: [URL]) -> Set<String> { Set(u.compactMap { Bundle(url: $0)?.bundleIdentifier }) }
  return ids(NSWorkspace.shared.urlsForApplications(toOpen: URL(string: "https://example.com")!)).intersection(ids(NSWorkspace.shared.urlsForApplications(toOpen: UTType.html)))
}

/// Las capturadoras de video conectadas: traen el sonido de una consola. Se distinguen de un micrófono por su entrada digital.
struct Captura { let id: String, objeto: AudioObjectID }
let deCaptura = "captura:"
func capturas() -> [Captura] {
  func lista(_ o: AudioObjectID, _ s: AudioObjectPropertySelector, _ e: AudioObjectPropertyScope) -> [AudioObjectID] {
    var a = dir(s), n: UInt32 = 0; a.mScope = e
    guard AudioObjectGetPropertyDataSize(o, &a, 0, nil, &n) == noErr, n > 0 else { return [] }
    var L = [AudioObjectID](repeating: 0, count: Int(n) / 4); return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &L) == noErr ? L : []
  }
  return lista(sistema, kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal).compactMap { d in
    guard numero(d, kAudioDevicePropertyTransportType) == kAudioDeviceTransportTypeUSB, let u = texto(d, kAudioDevicePropertyDeviceUID),
      lista(d, kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput).contains(where: { [kAudioStreamTerminalTypeDigitalAudioInterface, kAudioStreamTerminalTypeHDMI].contains(numero($0, kAudioStreamPropertyTerminalType)) }) else { return nil }
    return Captura(id: deCaptura + u, objeto: d)
  }
}
func iconoConsola() -> NSImage {
  NSImage(size: NSSize(width: 92, height: 92), flipped: false) { r in
    NSGradient(starting: NSColor(red: 0.36, green: 0.80, blue: 0.30, alpha: 1), ending: NSColor(red: 0.07, green: 0.47, blue: 0.12, alpha: 1))!.draw(in: NSBezierPath(roundedRect: r.insetBy(dx: 8, dy: 8), xRadius: 17, yRadius: 17), angle: -90)
    if let s = NSImage(systemSymbolName: "gamecontroller.fill", accessibilityDescription: nil)?.withSymbolConfiguration(.init(pointSize: 34, weight: .semibold).applying(.init(paletteColors: [.white]))) { s.draw(in: NSRect(x: r.midX - s.size.width / 2, y: r.midY - s.size.height / 2, width: s.size.width, height: s.size.height)) }
    return true }
}

// MARK: - Canales: lo que suena a través de Matiz
class Canal {
  let clave: String; let gan = UnsafeMutablePointer<Float>.allocate(capacity: 4)   // 0 deseada, 1 actual, 2 pico recibido, 3 nivel para dibujar
  var error: String?
  init(clave: String, vol: Float) { self.clave = clave; gan[0] = vol * vol; gan[1] = vol * vol; gan[2] = 0; gan[3] = 0 }
  deinit { gan.deallocate() }
}
/// Silencia la app y, si hace falta, la vuelve a sonar con otro volumen.
final class CanalApp: Canal {
  private var tap = AudioObjectID(0), agr = AudioObjectID(0), io: AudioDeviceIOProcID?
  init(clave: String, ids: [AudioObjectID], vol: Float, salida: String) {
    super.init(clave: clave, vol: vol)
    let d = CATapDescription(stereoMixdownOfProcesses: ids); d.uuid = UUID(); d.name = "Matiz"; d.isPrivate = true
    d.muteBehavior = .mutedWhenTapped   // silencio = volumen 0 por la misma vía: así OBS recibe siempre la música igual
    var e = AudioHardwareCreateProcessTap(d, &tap); if e != noErr { error = "tap \(e)"; return }
    let conf: [String: Any] = [kAudioAggregateDeviceNameKey: "Matiz", kAudioAggregateDeviceUIDKey: "io.github.itlsz.matiz." + UUID().uuidString,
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
        a += (q - a) * 0.002; let l = op[i * 2], r = op[i * 2 + 1]; pico = max(pico, abs(l), abs(r))
        if c >= 2 { sp[i * c] = l * a; sp[i * c + 1] = r * a } else if let x = otro { sp[i] = l * a; x[i] = r * a } else { sp[i] = (l + r) * 0.5 * a }
      }
      g[1] = a; g[2] = max(g[2], pico); g[3] = max(g[3], pico)
    }
    if e != noErr { error = "mezcla \(e)"; cierra(); return }
    e = AudioDeviceStart(agr, io); if e != noErr { error = "inicio \(e)"; cierra() }
  }
  func cierra() {
    if agr != 0 { if let io { AudioDeviceStop(agr, io); AudioDeviceDestroyIOProcID(agr, io) }; AudioHardwareDestroyAggregateDevice(agr); agr = 0; io = nil }
    if tap != 0 { AudioHardwareDestroyProcessTap(tap); tap = 0 }
  }
  deinit { cierra() }
}
/// Pasa sonido entre dos aparatos con relojes distintos: guarda lo justo y ajusta la velocidad sin que se note.
/// Escribe un hilo de audio y lee otro. La lectura va siempre un bloque por detrás, así que no hacen falta bloqueos.
final class Puente {
  private let N = 16384, d: UnsafeMutablePointer<Float>, w: UnsafeMutablePointer<Int>; private var r = 0.0, media = 0.0, lista = false, desde = 0, margen = 64.0
  private(set) var saltos = 0; let razon: Double, bloque: Int
  init(entra: Double, sale: Double, bloque: Int) { razon = entra / sale; self.bloque = bloque; d = .allocate(capacity: N * 2); d.initialize(repeating: 0, count: N * 2); w = .allocate(capacity: 1); w.pointee = 0 }
  deinit { d.deallocate(); w.deallocate() }
  func mete(_ n: Int, _ f: (Int) -> (Float, Float)) { let k = w.pointee; for i in 0..<n { let j = ((k + i) & (N - 1)) * 2, x = f(i); d[j] = x.0; d[j + 1] = x.1 }; w.pointee = k + n }
  func saca(_ n: Int, _ f: (Int, Float, Float) -> Void) {
    let k = w.pointee, meta = Double(n) * razon + Double(bloque) + margen; var hay = Double(k) - r
    if lista, hay < Double(n) * razon * 1.004 + 4 || hay > meta * 3 { lista = false; desde = k; saltos += 1; margen = min(1024, margen + 96) }   // un bloque llegó tarde o un aparato se detuvo: más margen
    if !lista { guard Double(k - desde) > meta + 4 else { return }; r = Double(k) - meta; hay = meta; media = meta; lista = true }   // silencio hasta tener sonido nuevo
    media += (hay - media) * 0.01; let paso = razon * (1 + min(0.003, max(-0.003, (media - meta) / 240_000)))
    for i in 0..<n {
      let e = Int(r), x = Float(r - Double(e)); var s: (Float, Float) = (0, 0)
      for c in 0..<2 {   // curva entre cuatro muestras: conserva los agudos mejor que una recta
        let a = d[((e - 1) & (N - 1)) * 2 + c], b = d[(e & (N - 1)) * 2 + c], g = d[((e + 1) & (N - 1)) * 2 + c], h = d[((e + 2) & (N - 1)) * 2 + c]
        let v = b + 0.5 * x * (g - a + x * (2 * a - 5 * b + 4 * g - h + x * (3 * (b - g) + h - a))); if c == 0 { s.0 = v } else { s.1 = v }
      }
      f(i, s.0, s.1); r += paso
    }
  }
}
/// Hace sonar una capturadora por la salida de la Mac. OBS la sigue recibiendo igual: solo se escucha una copia.
final class CanalCaptura: Canal {
  private var ent = AudioObjectID(0), sal = AudioObjectID(0), ioE: AudioDeviceIOProcID?, ioS: AudioDeviceIOProcID?; private(set) var puente: Puente?
  init(clave: String, captura: AudioObjectID, vol: Float, salida: AudioObjectID) {
    super.init(clave: clave, vol: vol); ent = captura; sal = salida
    func hz(_ o: AudioObjectID) -> Double { var a = dir(kAudioDevicePropertyNominalSampleRate), v = 0.0, n = UInt32(8); return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &v) == noErr ? v : 0 }
    for o in [ent, sal] { var a = dir(kAudioDevicePropertyBufferFrameSize), v: UInt32 = 256; AudioObjectSetPropertyData(o, &a, 0, nil, 4, &v) }   // bloques cortos, menos retraso; solo cuenta para Matiz
    guard hz(ent) > 0, hz(sal) > 0 else { error = "hz"; return }
    let p = Puente(entra: hz(ent), sale: hz(sal), bloque: Int(numero(ent, kAudioDevicePropertyBufferFrameSize))), g = gan; puente = p
    var e = AudioDeviceCreateIOProcIDWithBlock(&ioE, ent, nil) { _, E, _, _, _ in
      let b = E.pointee.mBuffers, c = Int(b.mNumberChannels); guard c > 0, let x = b.mData?.assumingMemoryBound(to: Float.self) else { return }
      var pico: Float = 0; p.mete(Int(b.mDataByteSize) / (4 * c)) { i in let l = x[i * c], r = c > 1 ? x[i * c + 1] : l; pico = max(pico, abs(l), abs(r)); return (l, r) }
      g[2] = max(g[2], pico); g[3] = max(g[3], pico)
    }
    if e != noErr { error = "entrada \(e)"; return }
    e = AudioDeviceCreateIOProcIDWithBlock(&ioS, sal, nil) { _, _, _, S, _ in
      let S = UnsafeMutableAudioBufferListPointer(S); for b in S { if let q = b.mData { memset(q, 0, Int(b.mDataByteSize)) } }
      guard let s = S.first, let q = s.mData?.assumingMemoryBound(to: Float.self) else { return }
      let c = Int(s.mNumberChannels), otro = c == 1 && S.count > 1 ? S[1].mData?.assumingMemoryBound(to: Float.self) : nil; var a = g[1]; let meta = g[0]
      p.saca(Int(s.mDataByteSize) / (4 * max(c, 1))) { i, l, r in
        a += (meta - a) * 0.002
        if c >= 2 { q[i * c] = l * a; q[i * c + 1] = r * a } else if let x = otro { q[i] = l * a; x[i] = r * a } else { q[i] = (l + r) * 0.5 * a }
      }
      g[1] = a
    }
    if e != noErr { error = "salida \(e)"; return }
    e = AudioDeviceStart(ent, ioE); if e == noErr { e = AudioDeviceStart(sal, ioS) }; if e != noErr { error = "inicio \(e)" }
  }
  deinit { for (o, i) in [(ent, ioE), (sal, ioS)] { if let i { AudioDeviceStop(o, i); AudioDeviceDestroyIOProcID(o, i) } } }
}

// MARK: - Estado
struct Ficha: Identifiable { let id: String; var nombre: String; var icono: NSImage; var vol: Double; var mudo: Bool; var suena: Bool; var color = Color.cyan }
@MainActor final class Niveles: ObservableObject { @Published var v: [String: Double] = [:]; @Published var entrada = 1.0 }

@MainActor final class Mezcla: ObservableObject {
  @Published var apps: [Ficha] = []; @Published var aviso = ""; @Published var faltaPermiso: String?; @Published var inicio = false
  func alEncender(_ v: Bool) { do { if v { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch { print("inicio:", error.localizedDescription) }; inicio = SMAppService.mainApp.status == .enabled }
  // programas de transmisión: el sonido del directo pasa por ellos y nunca se tocan
  let intocables = ["com.obsproject.obs-studio", "com.tiktok.livestudio.desktop", Bundle.main.bundleIdentifier ?? "io.github.itlsz.matiz"]
  /// Con OBS abierto, Spotify pasa siempre por aquí, incluso al 100 %: así la música llega al directo con un nivel constante.
  let conOBS = ["com.spotify.client"]
  var siempre: [String] { NSRunningApplication.runningApplications(withBundleIdentifier: "com.obsproject.obs-studio").isEmpty ? [] : conOBS }
  let niveles = Niveles(); private var colores: [String: Color] = [:]
  private var canales: [String: Canal] = [:], vistas: [String: Date] = [:], fichas: [String: Origen] = [:], quien: [AudioObjectID: (pid_t, String)] = [:], espera: [String: Int] = [:], webs = navegadores(), consolas = capturas()
  private let D = UserDefaults.standard; private var pidiendo = false
  private func vol(_ b: String) -> Double { D.object(forKey: "vol." + b) as? Double ?? 1 }
  // una capturadora empieza callada: solo se escucha si alguien la enciende
  private func mudo(_ b: String) -> Bool { D.object(forKey: "mudo." + b) as? Bool ?? b.hasPrefix(deCaptura) }

  func arranca() {
    revisa()
    for s in [kAudioHardwarePropertyProcessObjectList, kAudioHardwarePropertyDefaultOutputDevice] { var a = dir(s); AudioObjectAddPropertyListenerBlock(sistema, &a, .main) { _, _ in Task { @MainActor in self.revisa() } } }
    var a = dir(kAudioHardwarePropertyDevices); AudioObjectAddPropertyListenerBlock(sistema, &a, .main) { _, _ in Task { @MainActor in self.consolas = capturas(); self.revisa() } }
    // al despertar la Mac los canales pueden quedar mudos: se rehacen
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in Task { @MainActor in self.canales = [:]; self.revisa() } }
    // un navegador recién instalado también cuenta
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main) { _ in Task { @MainActor in self.webs = navegadores(); self.revisa() } }
    Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in Task { @MainActor in self.revisa() } }
  }
  func pon(_ id: String, vol x: Double) {
    let v = x > 0.985 ? 1 : max(0, x); D.set(v, forKey: "vol." + id); if v > 0 { D.set(false, forKey: "mudo." + id) }
    if let c = canales[id], v < 1 || siempre.contains(id) { c.gan[0] = Float(v * v); if let i = apps.firstIndex(where: { $0.id == id }) { apps[i].vol = v; apps[i].mudo = mudo(id) } } else { revisa() }
  }
  func mide() {   // solo mientras la ventana está abierta
    var n: [String: Double] = [:]; for (id, c) in canales { let p = Double(c.gan[3]).squareRoot(); c.gan[3] = 0; n[id] = max(p, (niveles.v[id] ?? 0) * 0.86) }; if n != niveles.v { niveles.v = n }
  }
  func color(_ id: String, _ i: NSImage) -> Color { if let c = colores[id] { return c }; let c = tinte(i); colores[id] = c; return c }
  func silencia(_ id: String) { D.set(!mudo(id), forKey: "mudo." + id); revisa() }

  func revisa() {
    var G: [String: (ids: [AudioObjectID], suena: Bool)] = [:]
    let P = procesos(); quien = quien.filter { P.contains($0.key) }
    for o in P {
      let pid = pid_t(bitPattern: numero(o, kAudioProcessPropertyPID)); if pid <= 0 { continue }
      let id: String
      if let q = quien[o], q.0 == pid { id = q.1 } else {
        let f = origen(pid, o); id = f.id; if fichas[id] == nil { fichas[id] = f }
        if id != delSistema && !id.hasPrefix("/") { quien[o] = (pid, id) }   // sin app todavía: se vuelve a mirar, puede estar arrancando
      }
      if intocables.contains(id) { continue }
      let s = numero(o, kAudioProcessPropertyIsRunningOutput) != 0; var g = G[id] ?? ([], false); g.ids.append(o); g.suena = g.suena || s; G[id] = g; if s { vistas[id] = Date() }
    }
    // toda app abierta que pueda sonar sale en la lista, aunque ahora esté callada: las que ya prepararon el audio, los navegadores y las que sonaron antes
    var abiertas = Set<String>()
    for a in NSWorkspace.shared.runningApplications where a.activationPolicy == .regular {
      guard let id = a.bundleIdentifier ?? a.bundleURL?.path, !intocables.contains(id), G[id] != nil || webs.contains(id) || vistas[id] != nil else { continue }
      if fichas[id] == nil { guard let f = a.bundleURL.flatMap(deApp) else { continue }; fichas[id] = f }
      abiertas.insert(id); if G[id] == nil { G[id] = ([], false) }
    }
    for id in vistas.keys where G[id] == nil { vistas[id] = nil }
    let fijas = siempre, salida = AudioObjectID(numero(sistema, kAudioHardwarePropertyDefaultOutputDevice)), sal = texto(salida, kAudioDevicePropertyDeviceUID) ?? ""
    var fallo = "", permiso: String?
    for k in consolas {
      let id = k.id, v = vol(id), prendida = !mudo(id) && v > 0; abiertas.insert(id)
      if fichas[id] == nil { fichas[id] = Origen(id: id, nombre: T("Consola", "Console") + " (\(texto(k.objeto, kAudioObjectPropertyName) ?? "HDMI"))", icono: iconoConsola()) }
      let p = AVCaptureDevice.authorizationStatus(for: .audio)
      if prendida, p == .notDetermined { if !pidiendo { pidiendo = true; AVCaptureDevice.requestAccess(for: .audio) { _ in Task { @MainActor in self.pidiendo = false; self.revisa() } } } }
      else if prendida, p != .authorized { fallo = T("Para oír la consola, permite el micrófono a Matiz.", "To hear the console, allow Matiz to use the microphone."); permiso = "Privacy_Microphone" }
      if prendida, p == .authorized, salida != 0 {
        let clave = "\(k.objeto)|\(sal)"; if canales[id]?.clave != clave { canales[id] = nil; canales[id] = CanalCaptura(clave: clave, captura: k.objeto, vol: Float(v), salida: salida) }
        let c = canales[id]!; c.gan[0] = Float(v * v); if let e = c.error { fallo = T("No pude reproducir la consola (\(e)).", "Couldn’t play the console (\(e)).") }
      } else { canales[id] = nil }   // callada no se abre: así macOS no muestra el aviso de micrófono en uso
    }
    for (id, g) in G {
      let v = vol(id), m = mudo(id) || v == 0
      if g.ids.isEmpty { canales[id] = nil; espera[id] = nil; continue }              // abierta, pero todavía sin audio
      if !m && v >= 0.995 && !fijas.contains(id) { canales[id] = nil; espera[id] = nil; continue }              // al 100 % no se interviene
      let clave = "\(g.ids.sorted())|\(sal)"
      if canales[id]?.clave != clave { canales[id] = nil; canales[id] = CanalApp(clave: clave, ids: g.ids.sorted(), vol: Float(m ? 0 : v), salida: sal) }
      let c = canales[id]!; c.gan[0] = m ? 0 : Float(v * v); if let e = c.error { fallo = T("No pude controlar una app (\(e)).", "Couldn’t control an app (\(e)).") }
      // sin permiso macOS entrega silencio: avisa si la app suena y no llega nada
      if g.suena { if c.gan[2] == 0 { espera[id, default: 0] += 1 } else { espera[id] = 0 } }
    }
    let conectadas = Set(consolas.map(\.id)); for id in canales.keys where G[id] == nil && !conectadas.contains(id) { canales[id] = nil; espera[id] = nil }
    if fallo.isEmpty, espera.values.contains(where: { $0 >= 5 }) { fallo = T("Si una app no se oye, falta el permiso de audio.", "If an app has gone silent, audio permission is missing."); permiso = "Privacy_AudioCapture" }
    aviso = fallo; faltaPermiso = permiso
    // primero lo que ha sonado y después lo que está listo para sonar. Lo que no tiene ventana se va al minuto de callarse
    for id in conectadas { G[id] = ([], (canales[id]?.gan[3] ?? 0) > 0) }
    apps = G.filter { g in abiertas.contains(g.key) || vistas[g.key].map { Date().timeIntervalSince($0) < 60 } ?? false }
      .compactMap { id, g in fichas[id].map { Ficha(id: id, nombre: $0.nombre, icono: $0.icono, vol: vol(id), mudo: mudo(id), suena: g.suena, color: color(id, $0.icono)) } }
      .sorted { a, b in let x = vistas[a.id] != nil, y = vistas[b.id] != nil; return x != y ? x : a.nombre.localizedStandardCompare(b.nombre) == .orderedAscending }
    if ent["REGISTRO"] != nil { print(apps.map { "\($0.id) vol=\($0.vol) mudo=\($0.mudo) suena=\($0.suena) canal=\(canales[$0.id] != nil) recibe=\(canales[$0.id]?.gan[2] ?? -1)\((canales[$0.id] as? CanalCaptura)?.puente.map { " cortes=\($0.saltos)" } ?? "")" }.joined(separator: " ; "), aviso); for c in canales.values { c.gan[2] = 0 } }
  }
}

// MARK: - Ventanita
/// El color más vivo del icono de la app: cada barra lleva el suyo.
func tinte(_ i: NSImage) -> Color {
  let n = 24; guard let b = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: n, pixelsHigh: n, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return .cyan }
  NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: b); i.draw(in: NSRect(x: 0, y: 0, width: n, height: n)); NSGraphicsContext.restoreGraphicsState()
  var c = [Double](repeating: 0, count: 12), H = c, S = c
  for x in 0..<n { for y in 0..<n { guard let p = b.colorAt(x: x, y: y), p.alphaComponent > 0.6 else { continue }; let s = Double(p.saturationComponent), v = Double(p.brightnessComponent), w = s * s * v; let k = min(11, Int(p.hueComponent * 12)); c[k] += w; H[k] += w * Double(p.hueComponent); S[k] += w * s } }
  let k = c.indices.max { c[$0] < c[$1] }!; return c[k] < 6 ? Color(hue: 0.53, saturation: 0.25, brightness: 1) : Color(hue: H[k] / c[k], saturation: min(0.85, max(0.55, S[k] / c[k])), brightness: 1)
}
/// La M de Matiz, hecha con barras de ecualizador (inicio y alto de cada una, de 0 a 1).
let barrasM: [(CGFloat, CGFloat)] = [(0, 1), (0.42, 0.46), (0.16, 0.46), (0.42, 0.46), (0, 1)]
func iconoBarra() -> NSImage {
  let i = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
    NSColor.black.setFill(); for (k, b) in barrasM.enumerated() { NSBezierPath(roundedRect: NSRect(x: 1.5 + CGFloat(k) * 3.2, y: 2.5 + b.0 * 13, width: 2.2, height: b.1 * 13), xRadius: 1.1, yRadius: 1.1).fill() }; return true }
  i.isTemplate = true; i.accessibilityDescription = "Matiz"; return i
}
struct Rampa: View {
  let f: Ficha; let m: Mezcla; @ObservedObject var n: Niveles
  var body: some View {
    GeometryReader { g in
      Canvas { c, s in
        let N = 30, hueco = 3.0, w = (s.width - hueco * Double(N - 1)) / Double(N), llega = f.vol * n.entrada * Double(N), nivel = n.v[f.id]
        for i in 0..<N {
          let q = Double(i + 1) / Double(N), h = 6 + (s.height - 6) * pow(q, 1.35), r = Path(roundedRect: CGRect(x: Double(i) * (w + hueco), y: s.height - h, width: w, height: h), cornerRadius: w / 2)
          let prendida = Double(i) + 0.5 < llega, vibra = nivel.map { q <= $0 * f.vol } ?? true
          if f.mudo { c.fill(r, with: .color(.white.opacity(nivel != nil && vibra ? 0.34 : 0.13))) }
          else if prendida { c.fill(r, with: .color(f.color.opacity(vibra ? 1 : 0.5))) }
          else { c.fill(r, with: .color(.white.opacity(0.13))) }
        }
      }
      .contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onChanged { m.pon(f.id, vol: $0.location.x / g.size.width) })
    }
    .frame(height: 34).accessibilityElement().accessibilityLabel(T("Volumen de \(f.nombre)", "\(f.nombre) volume")).accessibilityValue(f.mudo ? T("En silencio", "Muted") : "\(Int((f.vol * 100).rounded())) %")
    .accessibilityAdjustableAction { m.pon(f.id, vol: min(1, max(0, f.vol + ($0 == .increment ? 0.05 : -0.05)))) }
  }
}
struct Fila: View {
  let f: Ficha; let m: Mezcla
  var body: some View {
    HStack(alignment: .bottom, spacing: 12) {
      Button { m.silencia(f.id) } label: {
        Image(nsImage: f.icono).resizable().frame(width: 46, height: 46).saturation(f.mudo ? 0 : 1).opacity(f.mudo ? 0.55 : 1)
          .overlay(alignment: .bottomTrailing) { if f.mudo { Image(systemName: "speaker.slash.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(.white).frame(width: 21, height: 21).background(Circle().fill(Color(red: 0.93, green: 0.22, blue: 0.33))).offset(x: 4, y: 3) } }
      }.buttonStyle(.plain).help(f.mudo ? T("Volver a oír \(f.nombre)", "Unmute \(f.nombre)") : T("Silenciar \(f.nombre) en esta Mac", "Mute \(f.nombre) on this Mac")).accessibilityLabel(f.mudo ? T("Volver a oír \(f.nombre)", "Unmute \(f.nombre)") : T("Silenciar \(f.nombre)", "Mute \(f.nombre)"))
      VStack(alignment: .leading, spacing: 5) {
        HStack(alignment: .firstTextBaseline) {
          Text(f.nombre).font(.system(size: 13, weight: .semibold, design: .rounded)).lineLimit(1); Spacer()
          Text(f.mudo ? T("En silencio", "Muted") : "\(Int((f.vol * 100).rounded()))").font(.system(size: f.mudo ? 12 : 17, weight: .bold, design: .rounded).monospacedDigit()).foregroundStyle(f.mudo ? Color.white.opacity(0.6) : f.color)
        }
        Rampa(f: f, m: m, n: m.niveles)
      }
    }
  }
}
struct Panel: View {
  @ObservedObject var m: Mezcla
  var lista: some View { VStack(alignment: .leading, spacing: 18) { ForEach(m.apps) { Fila(f: $0, m: m) } } }
  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        Text(T("Volumen por aplicación", "Volume by app")).font(.system(size: 15, weight: .bold, design: .rounded)); Spacer()
        Button { m.alEncender(!m.inicio) } label: {
          Image(systemName: "power").font(.system(size: 12, weight: .heavy)).foregroundStyle(m.inicio ? Color(red: 0.05, green: 0.07, blue: 0.16) : .white.opacity(0.65)).frame(width: 26, height: 26).background(Circle().fill(m.inicio ? Color(red: 0.36, green: 0.92, blue: 0.75) : .white.opacity(0.12)))
        }.buttonStyle(.plain).help(m.inicio ? T("Se abre al encender la Mac. Clic para quitarlo", "Opens at login. Click to turn off") : T("No se abre al encender la Mac. Clic para activarlo", "Doesn’t open at login. Click to turn on")).accessibilityLabel(T("Abrir al encender la Mac", "Open at login")).accessibilityValue(m.inicio ? T("Activado", "On") : T("Desactivado", "Off"))
      }
      if m.apps.isEmpty { Text(T("No hay ninguna app con sonido abierta.", "No apps with sound are open.")).foregroundStyle(.white.opacity(0.65)).font(.system(size: 13, design: .rounded)) }
      // con muchas apps la lista se desplaza en vez de salirse de la pantalla
      if m.apps.count > 8 { ScrollView { lista }.frame(height: 560) } else { lista }
      if !m.aviso.isEmpty { VStack(alignment: .leading, spacing: 8) {
        Text(m.aviso).font(.system(size: 12, design: .rounded)).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
        if let p = m.faltaPermiso { Button(T("Abrir Ajustes", "Open Settings")) { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?\(p)")!) }.controlSize(.small) }
      } }
    }.padding(18).frame(width: 340).foregroundStyle(.white)
  }
}

final class Ventana: NSPanel { override var canBecomeKey: Bool { true }; override func cancelOperation(_ s: Any?) { orderOut(nil) } }

@MainActor final class Delegado: NSObject, NSApplicationDelegate {
  let m = Mezcla(); var item: NSStatusItem!, ven: Ventana!, vista: NSHostingView<Panel>!, fuera: Any?, reloj: Timer?
  func applicationDidFinishLaunching(_ n: Notification) {
    if let f = ent["FOTO"] { return foto(f) }
    item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    item.button?.image = iconoBarra(); item.button?.toolTip = "Matiz"; item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp]); item.button?.action = #selector(abre); item.button?.target = self
    // la primera vez, ya instalada en Aplicaciones, queda para abrirse al encender (se puede quitar en la ventana)
    if Bundle.main.bundlePath.hasPrefix("/Applications/"), !UserDefaults.standard.bool(forKey: "inicioPuesto") { m.alEncender(true); UserDefaults.standard.set(m.inicio, forKey: "inicioPuesto") }; m.inicio = SMAppService.mainApp.status == .enabled
    arma(); m.arranca(); if ent["REGISTRO"] != nil { print("INICIO", SMAppService.mainApp.status.rawValue) }
  }
  func arma() {
    ven = Ventana(contentRect: NSRect(x: 0, y: 0, width: 320, height: 120), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
    ven.level = .popUpMenu; ven.isOpaque = false; ven.backgroundColor = .clear; ven.hasShadow = true; ven.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]; ven.isReleasedWhenClosed = false
    let f = NSVisualEffectView(); f.material = .hudWindow; f.blendingMode = .behindWindow; f.state = .active; f.wantsLayer = true; f.layer?.cornerRadius = 20; ven.appearance = NSAppearance(named: .darkAqua); f.layer?.cornerCurve = .continuous; f.layer?.masksToBounds = true
    let fondo = CAGradientLayer(); fondo.colors = [NSColor(red: 0.13, green: 0.12, blue: 0.30, alpha: 0.86).cgColor, NSColor(red: 0.05, green: 0.06, blue: 0.14, alpha: 0.93).cgColor]; let tapa = NSView(); tapa.wantsLayer = true; tapa.layer = fondo; tapa.autoresizingMask = [.width, .height]; tapa.frame = f.bounds; f.addSubview(tapa)
    vista = NSHostingView(rootView: Panel(m: m)); vista.translatesAutoresizingMaskIntoConstraints = false; f.addSubview(vista)
    NSLayoutConstraint.activate([vista.topAnchor.constraint(equalTo: f.topAnchor), vista.leadingAnchor.constraint(equalTo: f.leadingAnchor), vista.trailingAnchor.constraint(equalTo: f.trailingAnchor)]); ven.contentView = f
    fuera = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { _ in Task { @MainActor in if !self.enIcono() { self.cierra() } } }   // el clic en el icono lo atiende abre()
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.activeSpaceDidChangeNotification, object: nil, queue: .main) { _ in Task { @MainActor in self.cierra() } }
  }
  /// Pegada bajo la barra de menú de la pantalla donde se hizo clic, centrada en el icono y sin salirse.
  var ancla: (x: CGFloat, p: NSScreen)?
  func coloca() {
    guard let a = ancla else { return }
    let t = vista.fittingSize, v = a.p.visibleFrame, x = min(max(a.x - t.width / 2, v.minX + 8), v.maxX - t.width - 8)
    let r = NSRect(x: x.rounded(), y: (v.maxY - 6 - t.height).rounded(), width: t.width, height: t.height); if ven.frame != r { ven.setFrame(r, display: true); ven.invalidateShadow() }
  }
  func muestra() {
    m.revisa(); let q = NSEvent.mouseLocation, b = item.button?.window?.frame ?? .zero
    let bajo = NSScreen.screens.first { $0.frame.contains(q) && q.y > $0.visibleFrame.maxY - 4 }   // clic en la barra de esa pantalla
    let p = bajo ?? NSScreen.screens.first { $0.frame.contains(NSPoint(x: b.midX, y: b.midY)) } ?? NSScreen.main ?? NSScreen.screens[0]
    let enIcono = b.width > 0 && b.midX >= p.frame.minX && b.midX <= p.frame.maxX && (bajo == nil || abs(b.midX - q.x) < 40)
    ancla = (enIcono ? b.midX : q.x, p); coloca()
    if !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion { m.niveles.entrada = 0; let t0 = Date(); Timer.scheduledTimer(withTimeInterval: 1 / 60, repeats: true) { t in Task { @MainActor in let x = min(1, Date().timeIntervalSince(t0) / 0.45); self.m.niveles.entrada = 1 - pow(1 - x, 3) }; if Date().timeIntervalSince(t0) > 0.5 { t.invalidate() } } }
    ven.makeKeyAndOrderFront(nil); item.button?.highlight(true)
    reloj?.invalidate(); reloj = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in Task { @MainActor in if self.ven.isVisible { self.m.mide(); self.coloca() } else { self.cierra() } } }   // la altura sigue a la lista
  }
  /// ¿El ratón está sobre nuestro icono? Ahí no se cierra desde fuera, porque el mismo clic la volvía a abrir.
  func enIcono(_ q: NSPoint = NSEvent.mouseLocation) -> Bool { guard let a = ancla else { return false }; return a.p.frame.contains(q) && q.y > a.p.visibleFrame.maxY - 2 && abs(q.x - a.x) < 22 }
  func cierra() { ven.orderOut(nil); reloj?.invalidate(); reloj = nil; item.button?.highlight(false) }
  @objc func abre() {
    if NSApp.currentEvent?.type == .rightMouseUp { cierra(); let n = NSMenu(); n.addItem(withTitle: T("Salir de Matiz", "Quit Matiz"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: ""); item.menu = n; item.button?.performClick(nil); item.menu = nil; return }
    if ven.isVisible { cierra() } else { muestra() }
  }
  func foto(_ ruta: String) {   // dibujo de muestra, sin tocar el audio
    func i(_ p: String) -> NSImage { NSWorkspace.shared.icon(forFile: p) }
    let L: [(String, String, Double, Bool)] = [("Discord", "/Applications/Discord.app", 0.35, false), ("Microsoft Edge", "/Applications/Microsoft Edge.app", 0.64, false), ("Spotify", "/Applications/Spotify.app", 1, true), ("WhatsApp", "/Applications/WhatsApp.app", 1, false)]
    m.apps = L.filter { FileManager.default.fileExists(atPath: $0.1) }.map { Ficha(id: $0.0, nombre: $0.0, icono: i($0.1), vol: $0.2, mudo: $0.3, suena: true, color: tinte(i($0.1))) }; m.inicio = true; m.niveles.v = ["Spotify": 0.6, "Microsoft Edge": 0.7]
    let v = NSHostingView(rootView: Panel(m: m).background(LinearGradient(colors: [Color(red: 0.13, green: 0.12, blue: 0.30), Color(red: 0.05, green: 0.06, blue: 0.14)], startPoint: .top, endPoint: .bottom))), w = NSWindow(contentRect: NSRect(origin: .zero, size: v.fittingSize), styleMask: .borderless, backing: .buffered, defer: false); w.appearance = NSAppearance(named: .darkAqua); w.contentView = v
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { v.layoutSubtreeIfNeeded(); let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(v.bounds.width * 2), pixelsHigh: Int(v.bounds.height * 2), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!; r.size = v.bounds.size; v.cacheDisplay(in: v.bounds, to: r); try? r.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: ruta)); NSApp.terminate(nil) }
  }
}
let app = NSApplication.shared, del = MainActor.assumeIsolated { Delegado() }
app.setActivationPolicy(.accessory); app.delegate = del; app.run()
