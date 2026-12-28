// El icono de la barra de menú, su menú y la ventana.
import AppKit
import CoreAudio
import ServiceManagement
import SwiftUI

final class Ventana: NSPanel {
  override var canBecomeKey: Bool { true }
  override func cancelOperation(_ s: Any?) { orderOut(nil) }
}

@MainActor final class Delegado: NSObject, NSApplicationDelegate {
  let m = Mezcla(), novedades = Novedades()
  var item: NSStatusItem!, ven: Ventana!, vista: NSHostingView<Panel>!, fuera: Any?, reloj: Timer?
  func applicationDidFinishLaunching(_ n: Notification) {
    if let f = ent["FOTO"] { return foto(f) }
    item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    item.button?.image = iconoBarra()
    item.button?.toolTip = "Matiz"
    item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
    item.button?.action = #selector(abre)
    item.button?.target = self
    m.inicio = SMAppService.mainApp.status == .enabled
    arma()
    m.arranca()
    novedades.arranca()
    if ent["REGISTRO"] != nil { print("INICIO", SMAppService.mainApp.status.rawValue) }
    DispatchQueue.main.async { MainActor.assumeIsolated { self.saluda() } }
  }
  /// La primera vez, ya instalada en Aplicaciones, explica dónde está y pregunta si debe abrirse sola.
  func saluda() {
    let D = UserDefaults.standard
    guard Bundle.main.bundlePath.hasPrefix("/Applications/"), !D.bool(forKey: "inicioPuesto") else { return }
    D.set(true, forKey: "inicioPuesto")
    let a = NSAlert()
    a.messageText = T("Matiz ya está en tu barra de menú", "Matiz is now in your menu bar")
    a.informativeText = T(
      "Haz clic en la M para cambiar el volumen de cada app. ¿Quieres que se abra al encender la Mac?",
      "Click the M to change each app’s volume. Open it when your Mac starts?")
    a.addButton(withTitle: T("Abrir al encender", "Open at login"))
    a.addButton(withTitle: T("Ahora no", "Not now"))
    NSApp.activate(ignoringOtherApps: true)
    if a.runModal() == .alertFirstButtonReturn { m.alEncender(true) }
  }
  func arma() {
    ven = Ventana(
      contentRect: NSRect(x: 0, y: 0, width: 320, height: 120), styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered, defer: true)
    ven.level = .popUpMenu
    ven.isOpaque = false
    ven.backgroundColor = .clear
    ven.hasShadow = true
    ven.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
    ven.isReleasedWhenClosed = false
    let f = NSVisualEffectView()
    f.material = .hudWindow
    f.blendingMode = .behindWindow
    f.state = .active
    f.wantsLayer = true
    f.layer?.cornerRadius = 20
    ven.appearance = NSAppearance(named: .darkAqua)
    f.layer?.cornerCurve = .continuous
    f.layer?.masksToBounds = true
    let fondo = CAGradientLayer()
    fondo.colors = [
      NSColor(red: 0.13, green: 0.12, blue: 0.30, alpha: 0.86).cgColor,
      NSColor(red: 0.05, green: 0.06, blue: 0.14, alpha: 0.93).cgColor,
    ]
    let tapa = NSView()
    tapa.wantsLayer = true
    tapa.layer = fondo
    tapa.autoresizingMask = [.width, .height]
    tapa.frame = f.bounds
    f.addSubview(tapa)
    vista = NSHostingView(rootView: Panel(m: m, novedades: novedades))
    vista.translatesAutoresizingMaskIntoConstraints = false
    f.addSubview(vista)
    NSLayoutConstraint.activate([
      vista.topAnchor.constraint(equalTo: f.topAnchor), vista.leadingAnchor.constraint(equalTo: f.leadingAnchor),
      vista.trailingAnchor.constraint(equalTo: f.trailingAnchor),
    ])
    ven.contentView = f
    // el clic en el icono lo atiende abre()
    fuera = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { _ in
      Task { @MainActor in if !self.enIcono() { self.cierra() } }
    }
    NSWorkspace.shared.notificationCenter.addObserver(
      forName: NSWorkspace.activeSpaceDidChangeNotification, object: nil, queue: .main
    ) { _ in Task { @MainActor in self.cierra() } }
  }
  /// Pegada bajo la barra de menú de la pantalla donde se hizo clic, centrada en el icono y sin salirse.
  var ancla: (x: CGFloat, p: NSScreen)?
  func coloca() {
    guard let a = ancla else { return }
    let t = vista.fittingSize
    let v = a.p.visibleFrame
    let x = min(max(a.x - t.width / 2, v.minX + 8), v.maxX - t.width - 8)
    let r = NSRect(x: x.rounded(), y: (v.maxY - 6 - t.height).rounded(), width: t.width, height: t.height)
    if ven.frame != r {
      ven.setFrame(r, display: true)
      ven.invalidateShadow()
    }
  }
  func muestra() {
    m.revisa()
    let q = NSEvent.mouseLocation
    let b = item.button?.window?.frame ?? .zero
    // clic en la barra de esa pantalla
    let bajo = NSScreen.screens.first { $0.frame.contains(q) && q.y > $0.visibleFrame.maxY - 4 }
    let p =
      bajo ?? NSScreen.screens.first { $0.frame.contains(NSPoint(x: b.midX, y: b.midY)) } ?? NSScreen.main
      ?? NSScreen.screens[0]
    let enIcono =
      b.width > 0 && b.midX >= p.frame.minX && b.midX <= p.frame.maxX && (bajo == nil || abs(b.midX - q.x) < 40)
    ancla = (enIcono ? b.midX : q.x, p)
    coloca()
    if !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
      m.niveles.entrada = 0
      let t0 = Date()
      Timer.scheduledTimer(withTimeInterval: 1 / 60, repeats: true) { t in
        Task { @MainActor in
          let x = min(1, Date().timeIntervalSince(t0) / 0.45)
          self.m.niveles.entrada = 1 - pow(1 - x, 3)
        }
        if Date().timeIntervalSince(t0) > 0.5 { t.invalidate() }
      }
    }
    ven.makeKeyAndOrderFront(nil)
    item.button?.highlight(true)
    reloj?.invalidate()
    // la altura sigue a la lista
    reloj = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
      Task { @MainActor in
        if self.ven.isVisible {
          self.m.mide()
          self.coloca()
        } else {
          self.cierra()
        }
      }
    }
  }
  /// ¿El ratón está sobre nuestro icono? Ahí no se cierra desde fuera, porque el mismo clic la volvía a abrir.
  func enIcono(_ q: NSPoint = NSEvent.mouseLocation) -> Bool {
    guard let a = ancla else { return false }
    return a.p.frame.contains(q) && q.y > a.p.visibleFrame.maxY - 2 && abs(q.x - a.x) < 22
  }
  func cierra() {
    m.descansaOido()
    ven.orderOut(nil)
    reloj?.invalidate()
    reloj = nil
    item.button?.highlight(false)
  }
  @objc func abre() {
    if NSApp.currentEvent?.type == .rightMouseUp {
      cierra()
      item.menu = menu()
      item.button?.performClick(nil)
      item.menu = nil
      return
    }
    if ven.isVisible { cierra() } else { muestra() }
  }
  /// El menú del clic derecho: lo que se usa poco vive aquí y la ventana sigue sencilla.
  func menu() -> NSMenu {
    let n = NSMenu()
    let actual = salidaActual()
    func pon(_ titulo: String, _ accion: Selector, marcado: Bool = false, en destino: NSMenu? = nil) -> NSMenuItem {
      let i = NSMenuItem(title: titulo, action: accion, keyEquivalent: "")
      i.target = self
      i.state = marcado ? .on : .off
      (destino ?? n).addItem(i)
      return i
    }
    let lista = NSMenu()
    for s in salidas() {
      pon(s.nombre, #selector(cambiaSalida(_:)), marcado: s.id == actual, en: lista).tag = Int(s.id)
    }
    let sub = NSMenuItem(title: T("Salida de audio", "Audio output"), action: nil, keyEquivalent: "")
    sub.submenu = lista
    n.addItem(sub)
    _ = pon(T("Devolver todo al 100 %", "Reset everything to 100%"), #selector(restauraTodo))
    n.addItem(.separator())
    _ = pon(T("Abrir al encender la Mac", "Open at login"), #selector(cambiaInicio), marcado: m.inicio)
    _ = pon(
      T("Avisar de versiones nuevas", "Tell me about new versions"), #selector(cambiaAvisos),
      marcado: novedades.acepto == true)
    _ = pon(T("Ver la última versión…", "See the latest version…"), #selector(abreVersiones))
    let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    n.addItem(NSMenuItem(title: "Matiz \(v)", action: nil, keyEquivalent: ""))
    n.addItem(.separator())
    n.addItem(
      withTitle: T("Salir de Matiz", "Quit Matiz"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
    return n
  }
  @objc func cambiaSalida(_ i: NSMenuItem) { elige(salida: AudioObjectID(i.tag)) }
  @objc func restauraTodo() { m.restauraTodo() }
  @objc func cambiaInicio() { m.alEncender(!m.inicio) }
  @objc func cambiaAvisos() { novedades.avisa(novedades.acepto != true) }
  @objc func abreVersiones() { novedades.descarga() }
  func foto(_ ruta: String) {  // dibujo de muestra, sin tocar el audio
    func i(_ p: String) -> NSImage { NSWorkspace.shared.icon(forFile: p) }
    let L: [(String, String, Double, Bool)] = [
      ("Discord", "/Applications/Discord.app", 0.35, false),
      ("Microsoft Edge", "/Applications/Microsoft Edge.app", 0.64, false),
      ("Spotify", "/Applications/Spotify.app", 1, true), ("WhatsApp", "/Applications/WhatsApp.app", 1, false),
    ]
    m.apps = L.filter { FileManager.default.fileExists(atPath: $0.1) }.map {
      Ficha(
        id: $0.0, nombre: $0.0, icono: i($0.1), vol: $0.2, mudo: $0.3, suena: true, color: tinte(i($0.1)),
        salida: ent["TONO"] != nil && $0.0 == "Microsoft Edge" ? "muestra" : nil)
    }
    if ent["TONO"] != nil {
      var c = Salida(id: 0, uid: "casco", nombre: T("Audífonos", "Headphones"))
      c.simbolo = "headphones"
      m.aparatos = [c, Salida(id: 0, uid: "muestra", nombre: T("Parlantes", "Speakers"))]
      m.tonoSalida = c
      m.mac = c
    }
    m.inicio = true
    m.tonoEncendido = ent["TONO"] != nil
    m.tonoAbierto = m.tonoEncendido
    m.niveles.v = ["Spotify": 0.6, "Microsoft Edge": 0.7]
    novedades.muestra(ent["AVISO"] ?? "")
    let v = NSHostingView(
      rootView: Panel(m: m, novedades: novedades).background(
        LinearGradient(
          colors: [Color(red: 0.13, green: 0.12, blue: 0.30), Color(red: 0.05, green: 0.06, blue: 0.14)],
          startPoint: .top, endPoint: .bottom)))
    let w = NSWindow(
      contentRect: NSRect(origin: .zero, size: v.fittingSize), styleMask: .borderless, backing: .buffered, defer: false)
    w.appearance = NSAppearance(named: .darkAqua)
    w.contentView = v
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
      v.layoutSubtreeIfNeeded()
      w.setContentSize(v.fittingSize)
      v.layoutSubtreeIfNeeded()
      let r = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(v.bounds.width * 2), pixelsHigh: Int(v.bounds.height * 2),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)!
      r.size = v.bounds.size
      v.cacheDisplay(in: v.bounds, to: r)
      try? r.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: ruta))
      NSApp.terminate(nil)
    }
  }
}
