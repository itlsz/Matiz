import AVFoundation
// El estado: qué apps hay, a qué volumen van y cuáles necesitan canal.
import AppKit
import CoreAudio
import ServiceManagement
import SwiftUI

struct Ficha: Identifiable {
  let id: String
  var nombre: String
  var icono: NSImage
  var vol: Double
  var mudo: Bool
  var suena: Bool
  var color = Color.cyan
  var refuerzo = 1.0
  var salida: String?
  var sinTono = false
}
@MainActor final class Niveles: ObservableObject {
  @Published var v: [String: Double] = [:]
  @Published var entrada = 1.0
}

@MainActor final class Mezcla: ObservableObject {
  @Published var apps: [Ficha] = []
  @Published var aviso = ""
  @Published var faltaPermiso: String?
  @Published var inicio = false
  func alEncender(_ v: Bool) {
    do { if v { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch {
      print("inicio:", error.localizedDescription)
    }
    inicio = SMAppService.mainApp.status == .enabled
  }
  // programas de transmisión: el sonido del directo pasa por ellos y nunca se tocan
  let intocables = [
    "com.obsproject.obs-studio", "com.tiktok.livestudio.desktop",
    Bundle.main.bundleIdentifier ?? "io.github.itlsz.matiz",
  ]
  /// Con OBS abierto, Spotify pasa siempre por aquí, incluso al 100 %: así la música llega al directo con un nivel
  /// constante.
  let conOBS = ["com.spotify.client"]
  var siempre: [String] {
    NSRunningApplication.runningApplications(withBundleIdentifier: "com.obsproject.obs-studio").isEmpty ? [] : conOBS
  }
  /// Apps de llamadas: de fábrica no pasan por el ecualizador, para no estorbar a la cancelación de eco.
  let deLlamadas: Set = [
    "com.apple.FaceTime", "us.zoom.xos", "com.microsoft.teams", "com.microsoft.teams2", "com.hnc.Discord",
    "com.hnc.DiscordPTB", "com.hnc.DiscordCanary", "net.whatsapp.WhatsApp", "com.tinyspeck.slackmacgap",
    "com.skype.skype", "Cisco-Systems.Spark", "ru.keepcoder.Telegram", "com.tdesktop.Telegram",
    "org.whispersystems.signal-desktop", "com.viber.osx",
  ]

  // el ecualizador y las salidas
  @Published var tonoEncendido = UserDefaults.standard.bool(forKey: "ecualizador")
  @Published var tonoAbierto = UserDefaults.standard.bool(forKey: "tonoAbierto") {
    didSet { UserDefaults.standard.set(tonoAbierto, forKey: "tonoAbierto") }
  }
  @Published var tono = Sonido()
  @Published var tonoSalida = Salida(id: 0, uid: "", nombre: "")  // la salida que se está ajustando y su sonido
  @Published var aparatos: [Salida] = []
  @Published private(set) var enUso: [Salida] = []
  var mac = Salida(id: 0, uid: "", nombre: "")  // la salida actual de la Mac
  private var eligioSalida: String?, conTono = Set<String>(), otras = Set<String>(), microfono: [String: Date] = [:],
    curvas: [String: (barras: [Double], curva: Curva)] = [:]

  let niveles = Niveles()
  private var colores: [String: Color] = [:]
  private var canales: [String: Canal] = [:], vistas: [String: Date] = [:], fichas: [String: Origen] = [:],
    quien: [AudioObjectID: (pid_t, String)] = [:], espera: [String: Int] = [:], webs = navegadores(),
    consolas = capturas()
  private var fallos: [String: (clave: String, error: String, veces: Int, hasta: Date)] = [:]
  private var recibe: [String: Float] = [:], ultimaCuenta = Date.distantPast
  private var permisoVisto: EstadoPermiso?, consultando = false, ultimaConsulta = Date.distantPast
  private var oidos: [String: Oido] = [:], sordos = Set<String>(), suenan: [String: [AudioObjectID]] = [:],
    puedeOir = false  // para dibujar lo que no pasa por Matiz
  private var recibio = false  // ya llegó sonido alguna vez: el permiso está dado
  private let D = UserDefaults.standard
  private var pidiendo = false
  private func leido(_ campo: String, _ b: String) -> Any? { D.object(forKey: Reglas.clave(campo, b)) }
  private func guarda(_ campo: String, _ b: String, _ v: Any) { D.set(v, forKey: Reglas.clave(campo, b)) }
  private func vol(_ b: String) -> Double { leido("vol", b) as? Double ?? 1 }
  // una capturadora empieza callada: solo se escucha si alguien la enciende
  private func mudo(_ b: String) -> Bool { leido("mudo", b) as? Bool ?? b.hasPrefix(deCaptura) }
  private func refuerzo(_ b: String) -> Double { max(1, leido("refuerzo", b) as? Double ?? 1) }
  private func ganancia(_ b: String) -> Float { Reglas.ganancia(vol: vol(b), refuerzo: refuerzo(b), mudo: mudo(b)) }
  private func necesita(_ b: String, _ fijas: [String]) -> Bool {
    Reglas.necesitaCanal(
      vol: vol(b), refuerzo: refuerzo(b), mudo: mudo(b), fija: fijas.contains(b), tono: conTono.contains(b),
      otraSalida: otras.contains(b))
  }

  // MARK: Salida de cada app
  /// La salida elegida para una app. Si está desconectada, suena por la de la Mac y vuelve sola al conectarla.
  private func destino(_ b: String) -> Salida {
    (leido("salida", b) as? String).flatMap { u in aparatos.first { $0.uid == u } } ?? mac
  }
  func manda(_ id: String, a uid: String?) {
    if let uid {
      guarda("salida", id, uid)
      if let n = aparatos.first(where: { $0.uid == uid })?.nombre { guarda("aparato", uid, n) }
    } else {
      D.removeObject(forKey: Reglas.clave("salida", id))
    }
    revisa()
  }
  /// Con un solo aparato conectado no hay nada que elegir: la ventana no muestra las salidas.
  var variasSalidas: Bool { aparatos.filter { !$0.virtual }.count > 1 }
  var simboloMac: String { mac.simbolo }
  /// Dice cuál es la salida de la Mac, para que no haya que adivinarlo.
  var comoLaMac: String {
    let n = mac.nombre.isEmpty ? "" : " (\(mac.nombre))"
    return T("La misma de la Mac\(n)", "Same as the Mac\(n)")
  }
  /// El nombre de una salida, aunque ahora esté desconectada.
  func nombre(salida uid: String) -> String {
    aparatos.first { $0.uid == uid }?.nombre
      ?? T(
        "\(leido("aparato", uid) as? String ?? "Salida") (desconectada)",
        "\(leido("aparato", uid) as? String ?? "Output") (disconnected)")
  }

  // MARK: Ecualizador
  private func sinTono(_ b: String) -> Bool {
    leido("sintono", b) as? Bool ?? (deLlamadas.contains(b) || b == delSistema)
  }
  func quitaTono(_ id: String, _ si: Bool) {
    guarda("sintono", id, si)
    revisa()
  }
  /// Cada salida recuerda su sonido. Una que se usa por primera vez empieza con el último elegido.
  private func sonido(_ uid: String) -> Sonido {
    Sonido(guardado: leido("tono", uid)) ?? Sonido(guardado: D.object(forKey: "ultimoTono")) ?? Sonido()
  }
  private func curva(_ uid: String, _ hz: Double) -> Curva {
    if !tonoEncendido { return .plana }
    let b = sonido(uid).barras
    let k = "\(uid)|\(Int(hz))"
    if let c = curvas[k], c.barras == b { return c.curva }
    let c = Tono.curva(b, hz: hz)
    curvas[k] = (b, c)
    return c
  }
  private func curva(de id: String, _ uid: String, _ hz: Double) -> Curva {
    conTono.contains(id) ? curva(uid, hz) : .plana
  }
  private func aplicaTono() { for (id, c) in canales { c.filtro.pon(curva(de: id, c.salida, c.hz)) } }
  private func cambia(_ s: Sonido) {
    guarda("tono", tonoSalida.uid, s.guardado)
    D.set(s.guardado, forKey: "ultimoTono")
    tono = s
    if tonoEncendido { aplicaTono() } else { enciendeTono(true) }  // quien mueve una barra quiere oírla
  }
  func enciendeTono(_ si: Bool) {
    tonoEncendido = si
    D.set(si, forKey: "ecualizador")
    revisa()
  }
  func pasaSonido(_ n: Int) { cambia(tono.pasa(n)) }
  func mueveBarra(_ i: Int, a v: Double) {
    let s = tono.mueve(i, a: v)
    if s != tono { cambia(s) }
  }
  func ajustaTono(de uid: String) {
    eligioSalida = uid
    miraTono()
  }
  /// Lo que muestra el ecualizador: la salida de la Mac, u otra en uso si se eligió.
  private func miraTono() {
    var L = [mac]
    for id in otras {
      let d = destino(id)
      if !L.contains(d) { L.append(d) }
    }
    L = [mac] + L.dropFirst().sorted { $0.nombre.localizedStandardCompare($1.nombre) == .orderedAscending }
    if L != enUso { enUso = L }
    let s = L.first { $0.uid == eligioSalida } ?? mac
    let q = sonido(s.uid)
    if s != tonoSalida { tonoSalida = s }
    if q != tono { tono = q }
  }

  func arranca() {
    aparatos = salidas()
    revisa()
    for s in [kAudioHardwarePropertyProcessObjectList, kAudioHardwarePropertyDefaultOutputDevice] {
      var a = dir(s)
      AudioObjectAddPropertyListenerBlock(sistema, &a, .main) { _, _ in Task { @MainActor in self.revisa() } }
    }
    var a = dir(kAudioHardwarePropertyDevices)
    AudioObjectAddPropertyListenerBlock(sistema, &a, .main) { _, _ in
      Task { @MainActor in
        self.consolas = capturas()
        let L = salidas()
        if L != self.aparatos { self.aparatos = L }
        self.revisa()
      }
    }
    // al despertar la Mac los canales pueden quedar mudos: se rehacen
    NSWorkspace.shared.notificationCenter.addObserver(
      forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
    ) { _ in
      Task { @MainActor in
        self.canales = [:]
        self.fallos = [:]
        self.revisa()
      }
    }
    // un navegador recién instalado también cuenta
    NSWorkspace.shared.notificationCenter.addObserver(
      forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main
    ) { _ in
      Task { @MainActor in
        self.webs = navegadores()
        self.revisa()
      }
    }
    Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in Task { @MainActor in self.revisa() } }
  }
  func pon(_ id: String, vol x: Double) {
    let v = x > 0.985 ? 1 : max(0, x)
    guarda("vol", id, v)
    if v > 0 { guarda("mudo", id, false) }
    if let c = canales[id], c.error == nil, necesita(id, siempre) {
      c.pide(ganancia(id))
      if let i = apps.firstIndex(where: { $0.id == id }) {
        apps[i].vol = v
        apps[i].mudo = mudo(id)
      }
    } else {
      revisa()
    }
  }
  func mide() {  // solo mientras la ventana está abierta
    var n: [String: Double] = [:]
    func baja(_ id: String, _ p: Float) {
      let v = max(Double(p).squareRoot(), (niveles.v[id] ?? 0) * 0.86)
      n[id] = v < 0.004 ? 0 : v
    }
    for (id, c) in canales {
      baja(id, c.gan[3])
      c.gan[3] = 0
    }
    if puedeOir {  // lo que no pasa por Matiz también se dibuja: se escucha su nivel sin tocarlo
      for (id, o) in oidos where canales[id] != nil || suenan[id] != o.ids { oidos[id] = nil }
      // de a uno, para no trabar la ventana
      if let (id, ids) = suenan.first(where: {
        canales[$0.key] == nil && oidos[$0.key] == nil && !sordos.contains($0.key)
      }) {
        let o = Oido(ids: ids)
        if o.sirve { oidos[id] = o } else { sordos.insert(id) }
      }
      for a in apps where canales[a.id] == nil && !sordos.contains(a.id) {
        baja(a.id, oidos[a.id]?.nivel[0] ?? 0)
        oidos[a.id]?.nivel[0] = 0
      }
    }
    if n != niveles.v { niveles.v = n }
  }
  /// Al cerrar la ventana, Matiz deja de medir.
  func descansaOido() {
    oidos = [:]
    sordos = []
  }
  func color(_ id: String, _ i: NSImage) -> Color {
    if let c = colores[id] { return c }
    let c = tinte(i)
    colores[id] = c
    return c
  }
  func silencia(_ id: String) {
    guarda("mudo", id, !mudo(id))
    revisa()
  }
  func refuerza(_ id: String, _ x: Double) {
    guarda("refuerzo", id, x)
    if x > 1 { guarda("mudo", id, false) }
    revisa()
  }
  func restaura(_ id: String) {
    guarda("vol", id, 1.0)
    guarda("mudo", id, false)
    guarda("refuerzo", id, 1.0)
    revisa()
  }
  func restauraTodo() {
    for k in D.dictionaryRepresentation().keys where Reglas.seBorra(k) { D.removeObject(forKey: k) }
    revisa()
  }

  /// Cambia un canal por otro sin que la app se escape a todo volumen: el viejo sigue hasta que el nuevo funciona, y
  /// entonces uno baja y el otro sube.
  private func releva(_ viejo: Canal, por nuevo: Canal) {
    Task { @MainActor in
      var vueltas = 0
      while nuevo.gan[4] == 0, nuevo.error == nil, vueltas < 40 {
        try? await Task.sleep(nanoseconds: 25_000_000)
        vueltas += 1
      }
      viejo.gan[0] = 0
      try? await Task.sleep(nanoseconds: 20_000_000)
      nuevo.aguarda = false
      try? await Task.sleep(nanoseconds: 80_000_000)
      viejo.cierra()
    }
  }

  func revisa() {
    var G: [String: (ids: [AudioObjectID], suena: Bool)] = [:]
    let P = procesos()
    quien = quien.filter { P.contains($0.key) }
    for o in P {
      let pid = pid_t(bitPattern: numero(o, kAudioProcessPropertyPID))
      if pid <= 0 { continue }
      let id: String
      if let q = quien[o], q.0 == pid {
        id = q.1
      } else {
        let f = origen(pid, o)
        id = f.id
        if fichas[id] == nil { fichas[id] = f }
        // sin app todavía: se vuelve a mirar, puede estar arrancando
        if id != delSistema && !id.hasPrefix("/") { quien[o] = (pid, id) }
      }
      if intocables.contains(id) { continue }
      let s = numero(o, kAudioProcessPropertyIsRunningOutput) != 0
      var g = G[id] ?? ([], false)
      g.ids.append(o)
      g.suena = g.suena || s
      G[id] = g
      if s { vistas[id] = Date() }
      if tonoEncendido, webs.contains(id), numero(o, kAudioProcessPropertyIsRunningInput) != 0 {
        microfono[id] = Date()
      }
    }
    // toda app abierta que pueda sonar sale en la lista, aunque ahora esté callada: las que ya prepararon el audio,
    // los navegadores y las que sonaron antes
    var abiertas = Set<String>()
    for a in NSWorkspace.shared.runningApplications where a.activationPolicy == .regular {
      guard let id = a.bundleIdentifier ?? a.bundleURL?.path, !intocables.contains(id),
        G[id] != nil || webs.contains(id) || vistas[id] != nil
      else { continue }
      if fichas[id] == nil {
        guard let f = a.bundleURL.flatMap(deApp) else { continue }
        fichas[id] = f
      }
      abiertas.insert(id)
      if G[id] == nil { G[id] = ([], false) }
    }
    for id in vistas.keys where G[id] == nil { vistas[id] = nil }
    for id in microfono.keys where G[id] == nil { microfono[id] = nil }

    let fijas = siempre
    let dispositivo = salidaActual()
    let actual = Salida(
      id: dispositivo, uid: texto(dispositivo, kAudioDevicePropertyDeviceUID) ?? "",
      nombre: texto(dispositivo, kAudioObjectPropertyName) ?? "")
    if actual != mac { mac = actual }
    var ritmos: [AudioObjectID: Double] = [:]
    func ritmo(_ s: Salida) -> Double {
      if let h = ritmos[s.id] { return h }
      let h = frecuencia(s.id)
      ritmos[s.id] = h
      return h
    }
    let ids = Array(G.keys) + consolas.map(\.id)
    otras = Set(ids.filter { destino($0).uid != mac.uid })
    // al ecualizador entra lo que está abierto o sonó hace poco, menos lo que se excluyó y un navegador en llamada
    conTono =
      !tonoEncendido
      ? []
      : Set(
        ids.filter { id in
          !sinTono(id) && !Reglas.enLlamada(desdeMicrofono: microfono[id].map { Date().timeIntervalSince($0) })
            && (id.hasPrefix(deCaptura) || abiertas.contains(id)
              || vistas[id].map { Date().timeIntervalSince($0) < 60 } ?? false)
        })
    miraTono()
    if canales.values.contains(where: { $0 is CanalApp && $0.gan[2] > 0 }) { recibio = true }
    let pide = G.contains { !$0.value.ids.isEmpty && necesita($0.key, fijas) }
    let estado: EstadoPermiso = recibio ? .concedido : pide ? permisoVisto ?? estadoPermiso() : .desconocido
    // si no llega sonido, o falta el permiso, se pregunta otra vez: pudo cambiar en Ajustes con Matiz abierto
    if pide, !consultando, estado == .negado || espera.values.contains(where: { $0 >= 3 }),
      Date().timeIntervalSince(ultimaConsulta) > 5
    {
      consultando = true
      ultimaConsulta = Date()
      permisoDeAhora { r in
        self.consultando = false
        if r == .desconocido || r == estado { return }
        self.permisoVisto = r
        if r == .negado { self.recibio = false }
        self.revisa()
      }
    }
    var fallo = ""
    var ajustes: String?
    for k in consolas {
      let id = k.id
      let q = ganancia(id)
      let p = AVCaptureDevice.authorizationStatus(for: .audio)
      abiertas.insert(id)
      if fichas[id] == nil {
        fichas[id] = Origen(
          id: id, nombre: T("Consola", "Console") + " (\(texto(k.objeto, kAudioObjectPropertyName) ?? "HDMI"))",
          icono: iconoConsola())
      }
      if q > 0, p == .notDetermined {
        if !pidiendo {
          pidiendo = true
          AVCaptureDevice.requestAccess(for: .audio) { _ in
            Task { @MainActor in
              self.pidiendo = false
              self.revisa()
            }
          }
        }
      } else if q > 0, p != .authorized {
        fallo = T(
          "Para oír la consola, permite el micrófono a Matiz.",
          "To hear the console, allow Matiz to use the microphone.")
        ajustes = "Privacy_Microphone"
      }
      if q > 0, p == .authorized, dispositivo != 0 {
        let d = destino(id)
        let hz = ritmo(d)
        let clave = "\(k.objeto)|\(d.uid)|\(Int(hz))"
        let tono = curva(de: id, d.uid, hz)
        if canales[id]?.clave != clave {
          canales[id] = nil
          canales[id] = CanalCaptura(clave: clave, captura: k.objeto, ganancia: q, curva: tono, salida: d, hz: hz)
        }
        if let c = canales[id] {
          c.pide(q)
          c.filtro.pon(tono)
          if let e = c.error { fallo = T("No pude reproducir la consola (\(e)).", "Couldn’t play the console (\(e)).") }
        }
      } else {
        // callada no se abre: así macOS no muestra el aviso de micrófono en uso
        canales[id] = nil
      }
    }
    // el sonido recibido se mira cada 2 segundos, aunque se revise más a menudo
    let cuenta = Date().timeIntervalSince(ultimaCuenta) > 1.5
    if cuenta { ultimaCuenta = Date() }
    let sinTocar = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: ~0)!)
    var armados = 0
    var faltan = false
    for (id, g) in G {
      let d = destino(id)
      let hz = ritmo(d)
      let clave = "\(d.uid)|\(Int(hz))"
      let tono = curva(de: id, d.uid, hz)
      let soloTono = !Reglas.necesitaCanal(
        vol: vol(id), refuerzo: refuerzo(id), mudo: mudo(id), fija: fijas.contains(id), otraSalida: otras.contains(id))
      // reinicia su audio: el canal la espera
      if g.ids.isEmpty, CanalApp.vuelveSola, necesita(id, fijas), estado != .negado, let c = canales[id],
        c.error == nil, c.clave == clave
      {
        continue
      }
      // abierta pero sin audio, al 100 %, o sin permiso: suena como siempre. Sin permiso, un canal la dejaría muda
      if g.ids.isEmpty || !necesita(id, fijas) || estado == .negado {
        canales[id] = nil
        espera[id] = nil
        fallos[id] = nil
        continue
      }
      // lo callado se arma de a dos: encender el ecualizador no traba la ventana
      if soloTono, !g.suena, canales[id] == nil {
        if armados >= 2 {
          faltan = true
          continue
        }
        armados += 1
      }
      let ids = g.ids.sorted()
      var viejo = canales[id]
      if let c = viejo as? CanalApp, c.error == nil, c.clave == clave, c.ids != ids, !c.cambia(ids: ids) {
        c.error = "procesos"
        viejo = c
      }
      // un canal que falló se reintenta cada vez más tarde; si algo cambió, enseguida
      if viejo == nil || viejo?.error != nil || viejo?.clave != clave,
        fallos[id]?.clave != clave || Date() >= (fallos[id]?.hasta ?? .distantPast)
      {
        let sigue = viejo.flatMap { $0.error == nil ? $0 : nil }
        let nuevo = CanalApp(
          clave: clave, ids: ids, ganancia: ganancia(id), curva: tono, releva: sigue != nil, salida: d.uid, hz: hz)
        if let e = nuevo.error {  // si el anterior todavía funciona se queda: así una app en silencio no se escapa
          let n = fallos[id]?.clave == clave ? fallos[id]!.veces + 1 : 1
          fallos[id] = (clave, e, n, Date().addingTimeInterval(Reglas.reintento(fallos: n)))
          if sigue == nil { canales[id] = nuevo }
        } else {
          fallos[id] = nil
          canales[id] = nuevo
          if let sigue { releva(sigue, por: nuevo) }
        }
      }
      if let e = fallos[id]?.error {
        fallo = T(
          "No pude controlar una app (\(e)). Lo intentaré de nuevo.", "Couldn’t control an app (\(e)). I’ll try again.")
      }
      guard let c = canales[id] else { continue }
      c.pide(ganancia(id))
      c.filtro.pon(tono)
      (c as? CanalApp)?.descansa(
        !g.suena
          && Reglas.descansa(
            callada: vistas[id].map { Date().timeIntervalSince($0) } ?? .infinity, sinTocar: sinTocar,
            soloTono: soloTono)
      )
      if cuenta {
        recibe[id] = c.gan[2]
        c.gan[2] = 0
        if g.suena { espera[id] = recibe[id] == 0 ? (espera[id] ?? 0) + 1 : 0 }
      }
    }
    if faltan {
      Task { @MainActor in
        try? await Task.sleep(nanoseconds: 60_000_000)
        self.revisa()
      }
    }
    let conectadas = Set(consolas.map(\.id))
    for id in canales.keys where G[id] == nil && !conectadas.contains(id) {
      canales[id] = nil
      espera[id] = nil
      fallos[id] = nil
    }
    suenan = G.filter { $0.value.suena && canales[$0.key] == nil }.mapValues { $0.ids.sorted() }
    // sin permiso no se escucha, para no pedirlo solo por abrir la ventana
    puedeOir = recibio || estadoPermiso() == .concedido
    let permiso = pide && Reglas.faltaPermiso(estado, recibio: recibio, revisionesEnSilencio: espera.values.max() ?? 0)
    if permiso {
      fallo = T(
        "Falta el permiso de audio. Actívalo en Ajustes. Si sigue igual, vuelve a abrir Matiz.",
        "Audio permission is missing. Turn it on in Settings. If nothing changes, reopen Matiz.")
      ajustes = "Privacy_AudioCapture"
    }
    aviso = fallo
    faltaPermiso = ajustes
    // primero lo que ha sonado y después lo que está listo para sonar. Lo que no tiene ventana se va al minuto de
    // callarse
    for id in conectadas { G[id] = ([], (canales[id]?.gan[3] ?? 0) > 0) }
    apps = G.filter { g in abiertas.contains(g.key) || vistas[g.key].map { Date().timeIntervalSince($0) < 60 } ?? false
    }
    .compactMap { id, g in
      fichas[id].map {
        Ficha(
          id: id, nombre: $0.nombre, icono: $0.icono, vol: vol(id), mudo: mudo(id), suena: g.suena,
          color: color(id, $0.icono), refuerzo: refuerzo(id), salida: leido("salida", id) as? String,
          sinTono: sinTono(id))
      }
    }
    .sorted { a, b in
      let x = vistas[a.id] != nil
      let y = vistas[b.id] != nil
      return x != y ? x : a.nombre.localizedStandardCompare(b.nombre) == .orderedAscending
    }
    if ent["REGISTRO"] != nil {
      print(apps.map(registro).joined(separator: " ; "), "permiso=\(estado)", aviso)
      for c in canales.values where c is CanalCaptura { c.gan[2] = 0 }
    }
  }

  /// Una app en el registro de `REGISTRO=1`: cómo está y si llega su sonido.
  private func registro(_ f: Ficha) -> String {
    let canal = canales[f.id]
    let consola = canal as? CanalCaptura
    let datos = [
      f.id, "vol=\(f.vol)", "mudo=\(f.mudo)", "suena=\(f.suena)", "canal=\(canal != nil)",
      "tono=\(canal != nil && conTono.contains(f.id))", "salida=\(canal?.salida ?? "-")",
      "recibe=\(consola?.gan[2] ?? recibe[f.id] ?? -1)",
    ]
    let cortes = consola?.puente.map { ["cortes=\($0.saltos)"] } ?? []
    return (datos + cortes).joined(separator: " ")
  }
}
