// A qué app pertenece cada proceso con audio.
import AppKit
import CoreAudio
import UniformTypeIdentifiers

/// macOS sabe qué app pidió cada proceso ayudante (Safari, por ejemplo, suena desde uno del sistema).
let responsable = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "responsibility_get_pid_responsible_for_pid").map {
  unsafeBitCast($0, to: (@convention(c) (pid_t) -> pid_t).self)
}
/// Servicios del sistema que suenan en nombre de una app sin decir de cuál.
let servicios = ["/usr/libexec/avconferenced": "/System/Applications/FaceTime.app"]
func rutaDe(_ pid: pid_t) -> String? {
  var b = [UInt8](repeating: 0, count: 4096)
  guard pid > 0 else { return nil }
  let n = proc_pidpath(pid, &b, 4096)
  return n > 0 ? String(decoding: b.prefix(Int(n)), as: UTF8.self) : nil
}
struct Origen { let id: String, nombre: String, icono: NSImage }
/// Lo que suena sin una app detrás: avisos, voces y otros servicios de macOS.
let delSistema = "sistema"
func deApp(_ url: URL) -> Origen? {
  guard url.path.hasSuffix(".app"), FileManager.default.fileExists(atPath: url.path) else { return nil }
  // las apps de iPhone y algunos juegos no traen identificador a la vista: sirve su ruta
  return Origen(
    id: Bundle(url: url)?.bundleIdentifier ?? url.path,
    nombre: FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: ""),
    icono: NSWorkspace.shared.icon(forFile: url.path))
}
/// La app a la que pertenece un proceso con audio. Siempre devuelve algo: ningún sonido queda fuera de la lista.
func origen(_ pid: pid_t, _ objeto: AudioObjectID = 0) -> Origen {
  // la app más externa: los navegadores suenan desde ayudantes que viven dentro de ella
  func fuera(_ r: String) -> Origen? {
    r.range(of: ".app/").flatMap { deApp(URL(fileURLWithPath: String(r[..<$0.lowerBound]) + ".app")) }
  }
  // macOS conoce la app aunque corra desde una copia temporal (OBS y Chrome lo hacen para poder actualizarse)
  func conocida(_ p: pid_t) -> Origen? { NSRunningApplication(processIdentifier: p)?.bundleURL.flatMap(deApp) }
  let r = rutaDe(pid) ?? ""
  let interno = ["/System/Library/CoreServices/", "/System/Library/PrivateFrameworks/"]
  let macOS = {
    Origen(
      id: delSistema, nombre: T("Sonidos de macOS", "macOS sounds"),
      icono: NSImage(named: NSImage.computerName) ?? NSImage())
  }
  // el Centro de control y similares son piezas de macOS, no apps que alguien abra
  if interno.contains(where: r.hasPrefix), r != "/System/Library/CoreServices/Finder.app/Contents/MacOS/Finder" {
    return macOS()
  }
  if let o = fuera(r) ?? servicios[r].flatMap({ deApp(URL(fileURLWithPath: $0)) }) ?? conocida(pid) { return o }
  if let p = responsable?(pid), p > 0, p != pid, let o = rutaDe(p).flatMap(fuera) ?? conocida(p) { return o }
  if r.isEmpty, objeto != 0, let b = texto(objeto, kAudioProcessPropertyBundleID),
    let u = NSWorkspace.shared.urlForApplication(withBundleIdentifier: b), let o = deApp(u)
  {
    return o
  }
  if r.isEmpty || ["/System/", "/usr/libexec/", "/usr/sbin/", "/sbin/"].contains(where: r.hasPrefix) { return macOS() }
  // un programa suelto, como un juego en Java
  return Origen(
    id: r,
    nombre: NSRunningApplication(processIdentifier: pid)?.localizedName ?? URL(fileURLWithPath: r).lastPathComponent,
    icono: NSWorkspace.shared.icon(forFile: r))
}
/// Los navegadores instalados: apps que abren tanto enlaces como páginas web.
func navegadores() -> Set<String> {
  func ids(_ u: [URL]) -> Set<String> { Set(u.compactMap { Bundle(url: $0)?.bundleIdentifier }) }
  return ids(NSWorkspace.shared.urlsForApplications(toOpen: URL(string: "https://example.com")!)).intersection(
    ids(NSWorkspace.shared.urlsForApplications(toOpen: UTType.html)))
}
