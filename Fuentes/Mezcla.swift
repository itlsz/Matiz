// El estado: qué apps hay, a qué volumen van y cuáles necesitan canal.
import AppKit
import AVFoundation
import CoreAudio
import ServiceManagement
import SwiftUI

struct Ficha: Identifiable { let id: String; var nombre: String; var icono: NSImage; var vol: Double; var mudo: Bool; var suena: Bool; var color = Color.cyan; var refuerzo = 1.0 }
@MainActor final class Niveles: ObservableObject { @Published var v: [String: Double] = [:]; @Published var entrada = 1.0 }

@MainActor final class Mezcla: ObservableObject {
  @Published var apps: [Ficha] = []; @Published var aviso = ""; @Published var faltaPermiso: String?; @Published var inicio = false
  func alEncender(_ v: Bool) { do { if v { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch { print("inicio:", error.localizedDescription) }; inicio = SMAppService.mainApp.status == .enabled }
  // programas de transmisión: el sonido del directo pasa por ellos y nunca se tocan
  let intocables = ["com.obsproject.obs-studio", "com.tiktok.livestudio.desktop", Bundle.main.bundleIdentifier ?? "io.github.itlsz.matiz"]
  let deDirecto = ["com.obsproject.obs-studio", "com.tiktok.livestudio.desktop"]
  /// Con OBS abierto, Spotify pasa siempre por aquí, incluso al 100 %: así la música llega al directo con un nivel constante.
  let conOBS = ["com.spotify.client"]
  var siempre: [String] { NSRunningApplication.runningApplications(withBundleIdentifier: "com.obsproject.obs-studio").isEmpty ? [] : conOBS }
  /// Apps de llamadas. Los navegadores cuentan también cuando usan el micrófono. OBS no: lo tiene abierto siempre.
  let deLlamadas: Set<String> = ["com.apple.FaceTime", "us.zoom.xos", "com.microsoft.teams2", "com.microsoft.teams", "com.hnc.Discord", "com.hnc.DiscordPTB", "com.hnc.DiscordCanary", "com.tinyspeck.slackmacgap",
    "net.whatsapp.WhatsApp", "Cisco-Systems.Spark", "ru.keepcoder.Telegram", "org.whispersystems.signal-desktop"]
  /// Lo que está pasando y el momento que se aplica, que es el normal si los momentos están apagados.
  @Published var detectado = Momento.normal; @Published private(set) var momento = Momento.normal
  @Published var momentos = UserDefaults.standard.bool(forKey: "momentos") { didSet { D.set(momentos, forKey: "momentos"); revisa() } }
  private var enLlamada = Set<String>(), ultimoMicrofono = Date.distantPast
  let niveles = Niveles(); private var colores: [String: Color] = [:]
  private var canales: [String: Canal] = [:], vistas: [String: Date] = [:], fichas: [String: Origen] = [:], quien: [AudioObjectID: (pid_t, String)] = [:], espera: [String: Int] = [:], webs = navegadores(), consolas = capturas()
  private var fallos: [String: (clave: String, error: String, veces: Int, hasta: Date)] = [:]
  private var recibe: [String: Float] = [:], ultimaCuenta = Date.distantPast
  private var permisoVisto: EstadoPermiso?, consultando = false, ultimaConsulta = Date.distantPast
  private var recibio = false   // ya llegó sonido alguna vez: el permiso está dado
  private let D = UserDefaults.standard; private var pidiendo = false
  private func baja(_ b: String) -> Bool { momento == .llamada && b != delSistema && !enLlamada.contains(b) }
  /// Lo guardado para este momento o, si no hay nada, para el normal.
  private func leido(_ campo: String, _ b: String) -> Any? { D.object(forKey: Reglas.clave(campo, b, momento)) ?? D.object(forKey: Reglas.clave(campo, b, .normal)) }
  private func guarda(_ campo: String, _ b: String, _ v: Any) { D.set(v, forKey: Reglas.clave(campo, b, momento)) }
  private func vol(_ b: String) -> Double {
    let propio = momento == .normal ? nil : D.object(forKey: Reglas.clave("vol", b, momento)) as? Double
    return Reglas.volumen(normal: D.object(forKey: Reglas.clave("vol", b, .normal)) as? Double ?? 1, propio: propio, baja: baja(b))
  }
  // una capturadora empieza callada: solo se escucha si alguien la enciende
  private func mudo(_ b: String) -> Bool { leido("mudo", b) as? Bool ?? b.hasPrefix(deCaptura) }
  private func refuerzo(_ b: String) -> Double { max(1, leido("refuerzo", b) as? Double ?? 1) }
  private func ganancia(_ b: String) -> Float { Reglas.ganancia(vol: vol(b), refuerzo: refuerzo(b), mudo: mudo(b)) }
  private func necesita(_ b: String, _ fijas: [String]) -> Bool { Reglas.necesitaCanal(vol: vol(b), refuerzo: refuerzo(b), mudo: mudo(b), fija: fijas.contains(b)) }

  func arranca() {
    revisa()
    for s in [kAudioHardwarePropertyProcessObjectList, kAudioHardwarePropertyDefaultOutputDevice] { var a = dir(s); AudioObjectAddPropertyListenerBlock(sistema, &a, .main) { _, _ in Task { @MainActor in self.revisa() } } }
    var a = dir(kAudioHardwarePropertyDevices); AudioObjectAddPropertyListenerBlock(sistema, &a, .main) { _, _ in Task { @MainActor in self.consolas = capturas(); self.revisa() } }
    // al despertar la Mac los canales pueden quedar mudos: se rehacen
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in Task { @MainActor in self.canales = [:]; self.fallos = [:]; self.revisa() } }
    // un navegador recién instalado también cuenta
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main) { _ in Task { @MainActor in self.webs = navegadores(); self.revisa() } }
    Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in Task { @MainActor in self.revisa() } }
  }
  func pon(_ id: String, vol x: Double) {
    let v = x > 0.985 ? 1 : max(0, x); guarda("vol", id, v); if v > 0 { guarda("mudo", id, false) }
    if let c = canales[id], c.error == nil, necesita(id, siempre) { c.pide(ganancia(id)); if let i = apps.firstIndex(where: { $0.id == id }) { apps[i].vol = v; apps[i].mudo = mudo(id) } } else { revisa() }
  }
  func mide() {   // solo mientras la ventana está abierta
    var n: [String: Double] = [:]; for (id, c) in canales { let p = Double(c.gan[3]).squareRoot(); c.gan[3] = 0; n[id] = max(p, (niveles.v[id] ?? 0) * 0.86) }; if n != niveles.v { niveles.v = n }
  }
  func color(_ id: String, _ i: NSImage) -> Color { if let c = colores[id] { return c }; let c = tinte(i); colores[id] = c; return c }
  func silencia(_ id: String) { guarda("mudo", id, !mudo(id)); revisa() }
  func refuerza(_ id: String, _ x: Double) { guarda("refuerzo", id, x); if x > 1 { guarda("mudo", id, false) }; revisa() }
  func restaura(_ id: String) { guarda("vol", id, 1.0); guarda("mudo", id, false); guarda("refuerzo", id, 1.0); revisa() }
  func restauraTodo() {
    for k in D.dictionaryRepresentation().keys where Reglas.seBorra(k) { D.removeObject(forKey: k) }
    revisa()
  }

  /// Cambia un canal por otro sin que la app se escape a todo volumen: el viejo sigue hasta que el nuevo funciona, y entonces uno baja y el otro sube.
  private func releva(_ viejo: Canal, por nuevo: Canal) {
    Task { @MainActor in
      var vueltas = 0
      while nuevo.gan[4] == 0, nuevo.error == nil, vueltas < 40 { try? await Task.sleep(nanoseconds: 25_000_000); vueltas += 1 }
      viejo.gan[0] = 0
      try? await Task.sleep(nanoseconds: 20_000_000)
      nuevo.aguarda = false
      try? await Task.sleep(nanoseconds: 80_000_000)
      viejo.cierra()
    }
  }

  func revisa() {
    var G: [String: (ids: [AudioObjectID], suena: Bool)] = [:]
    var llamando = Set<String>()
    let P = procesos(); quien = quien.filter { P.contains($0.key) }
    for o in P {
      let pid = pid_t(bitPattern: numero(o, kAudioProcessPropertyPID)); if pid <= 0 { continue }
      let id: String
      if let q = quien[o], q.0 == pid { id = q.1 } else {
        let f = origen(pid, o); id = f.id; if fichas[id] == nil { fichas[id] = f }
        if id != delSistema && !id.hasPrefix("/") { quien[o] = (pid, id) }   // sin app todavía: se vuelve a mirar, puede estar arrancando
      }
      if intocables.contains(id) { continue }
      if deLlamadas.contains(id) || webs.contains(id), numero(o, kAudioProcessPropertyIsRunningInput) != 0 { llamando.insert(id) }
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
    if !llamando.isEmpty { enLlamada = llamando; ultimoMicrofono = Date() }
    let hablando = Reglas.sigueLaLlamada(segundosSinMicrofono: Date().timeIntervalSince(ultimoMicrofono))
    let transmitiendo = deDirecto.contains { !NSRunningApplication.runningApplications(withBundleIdentifier: $0).isEmpty }
    let hay = Reglas.momento(transmitiendo: transmitiendo, enLlamada: hablando, activados: true), aplica = momentos ? hay : .normal
    if detectado != hay { detectado = hay }
    if momento != aplica { momento = aplica }

    let fijas = siempre, dispositivo = salidaActual(), sal = texto(dispositivo, kAudioDevicePropertyDeviceUID) ?? "", hz = Int(frecuencia(dispositivo))
    if canales.values.contains(where: { $0 is CanalApp && $0.gan[2] > 0 }) { recibio = true }
    let pide = G.contains { !$0.value.ids.isEmpty && necesita($0.key, fijas) }
    let estado: EstadoPermiso = recibio ? .concedido : pide ? permisoVisto ?? estadoPermiso() : .desconocido
    // si no llega sonido, o falta el permiso, se pregunta otra vez: pudo cambiar en Ajustes con Matiz abierto
    if pide, !consultando, estado == .negado || espera.values.contains(where: { $0 >= 3 }), Date().timeIntervalSince(ultimaConsulta) > 5 {
      consultando = true; ultimaConsulta = Date()
      permisoDeAhora { r in self.consultando = false; if r == .desconocido || r == estado { return }; self.permisoVisto = r; if r == .negado { self.recibio = false }; self.revisa() }
    }
    var fallo = "", ajustes: String?
    for k in consolas {
      let id = k.id, q = ganancia(id), p = AVCaptureDevice.authorizationStatus(for: .audio); abiertas.insert(id)
      if fichas[id] == nil { fichas[id] = Origen(id: id, nombre: T("Consola", "Console") + " (\(texto(k.objeto, kAudioObjectPropertyName) ?? "HDMI"))", icono: iconoConsola()) }
      if q > 0, p == .notDetermined { if !pidiendo { pidiendo = true; AVCaptureDevice.requestAccess(for: .audio) { _ in Task { @MainActor in self.pidiendo = false; self.revisa() } } } }
      else if q > 0, p != .authorized { fallo = T("Para oír la consola, permite el micrófono a Matiz.", "To hear the console, allow Matiz to use the microphone."); ajustes = "Privacy_Microphone" }
      if q > 0, p == .authorized, dispositivo != 0 {
        let clave = "\(k.objeto)|\(sal)|\(hz)"; if canales[id]?.clave != clave { canales[id] = nil; canales[id] = CanalCaptura(clave: clave, captura: k.objeto, ganancia: q, salida: dispositivo) }
        if let c = canales[id] { c.pide(q); if let e = c.error { fallo = T("No pude reproducir la consola (\(e)).", "Couldn’t play the console (\(e)).") } }
      } else { canales[id] = nil }   // callada no se abre: así macOS no muestra el aviso de micrófono en uso
    }
    // el sonido recibido se mira cada 2 segundos, aunque se revise más a menudo
    let cuenta = Date().timeIntervalSince(ultimaCuenta) > 1.5; if cuenta { ultimaCuenta = Date() }
    let clave = "\(sal)|\(hz)", sinTocar = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: ~0)!)
    for (id, g) in G {
      // abierta pero sin audio, al 100 %, o sin permiso: suena como siempre. Sin permiso, un canal la dejaría muda
      if g.ids.isEmpty, CanalApp.vuelveSola, necesita(id, fijas), estado != .negado, let c = canales[id], c.error == nil, c.clave == clave { continue }   // reinicia su audio: el canal la espera
      if g.ids.isEmpty || !necesita(id, fijas) || estado == .negado { canales[id] = nil; espera[id] = nil; fallos[id] = nil; continue }
      let ids = g.ids.sorted(); var viejo = canales[id]
      if let c = viejo as? CanalApp, c.error == nil, c.clave == clave, c.ids != ids, !c.cambia(ids: ids) { c.error = "procesos"; viejo = c }
      // un canal que falló se reintenta cada vez más tarde; si algo cambió, enseguida
      if viejo == nil || viejo?.error != nil || viejo?.clave != clave, fallos[id]?.clave != clave || Date() >= (fallos[id]?.hasta ?? .distantPast) {
        let sigue = viejo.flatMap { $0.error == nil ? $0 : nil }, nuevo = CanalApp(clave: clave, ids: ids, ganancia: ganancia(id), releva: sigue != nil, salida: sal)
        if let e = nuevo.error {   // si el anterior todavía funciona se queda: así una app en silencio no se escapa
          let n = fallos[id]?.clave == clave ? fallos[id]!.veces + 1 : 1; fallos[id] = (clave, e, n, Date().addingTimeInterval(Reglas.reintento(fallos: n)))
          if sigue == nil { canales[id] = nuevo }
        } else { fallos[id] = nil; canales[id] = nuevo; if let sigue { releva(sigue, por: nuevo) } }
      }
      if let e = fallos[id]?.error { fallo = T("No pude controlar una app (\(e)). Lo intentaré de nuevo.", "Couldn’t control an app (\(e)). I’ll try again.") }
      guard let c = canales[id] else { continue }
      c.pide(ganancia(id)); (c as? CanalApp)?.descansa(!g.suena && Reglas.descansa(callada: vistas[id].map { Date().timeIntervalSince($0) } ?? .infinity, sinTocar: sinTocar))
      if cuenta { recibe[id] = c.gan[2]; c.gan[2] = 0; if g.suena { espera[id] = recibe[id] == 0 ? (espera[id] ?? 0) + 1 : 0 } }
    }
    let conectadas = Set(consolas.map(\.id)); for id in canales.keys where G[id] == nil && !conectadas.contains(id) { canales[id] = nil; espera[id] = nil; fallos[id] = nil }
    let permiso = pide && Reglas.faltaPermiso(estado, recibio: recibio, revisionesEnSilencio: espera.values.max() ?? 0)
    if permiso { fallo = T("Falta el permiso de audio. Actívalo en Ajustes. Si sigue igual, vuelve a abrir Matiz.", "Audio permission is missing. Turn it on in Settings. If nothing changes, reopen Matiz."); ajustes = "Privacy_AudioCapture" }
    aviso = fallo; faltaPermiso = ajustes
    // primero lo que ha sonado y después lo que está listo para sonar. Lo que no tiene ventana se va al minuto de callarse
    for id in conectadas { G[id] = ([], (canales[id]?.gan[3] ?? 0) > 0) }
    apps = G.filter { g in abiertas.contains(g.key) || vistas[g.key].map { Date().timeIntervalSince($0) < 60 } ?? false }
      .compactMap { id, g in fichas[id].map { Ficha(id: id, nombre: $0.nombre, icono: $0.icono, vol: vol(id), mudo: mudo(id), suena: g.suena, color: color(id, $0.icono), refuerzo: refuerzo(id)) } }
      .sorted { a, b in let x = vistas[a.id] != nil, y = vistas[b.id] != nil; return x != y ? x : a.nombre.localizedStandardCompare(b.nombre) == .orderedAscending }
    if ent["REGISTRO"] != nil { print(apps.map { "\($0.id) vol=\($0.vol) mudo=\($0.mudo) suena=\($0.suena) canal=\(canales[$0.id] != nil) recibe=\(canales[$0.id] is CanalCaptura ? canales[$0.id]!.gan[2] : recibe[$0.id] ?? -1)\((canales[$0.id] as? CanalCaptura)?.puente.map { " cortes=\($0.saltos)" } ?? "")" }.joined(separator: " ; "), "momento=\(momento.rawValue) detectado=\(detectado.rawValue) permiso=\(estado)", aviso); for c in canales.values where c is CanalCaptura { c.gan[2] = 0 } }
  }
}
