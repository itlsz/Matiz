// El aviso de versiones nuevas: lo único de Matiz que se conecta a internet, y solo si la persona lo acepta.
import AppKit
import SwiftUI

@MainActor final class Novedades: ObservableObject {
  static let pagina = URL(string: "https://github.com/itlsz/Matiz/releases/latest")!
  // nil: todavía no se le ha preguntado
  @Published private(set) var acepto = UserDefaults.standard.object(forKey: "avisos") as? Bool
  @Published private(set) var nueva: String?
  private let D = UserDefaults.standard,
    instalada = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
  private var mirando = false

  func arranca() {
    if acepto == true, let v = D.string(forKey: "versionVista") { nueva = Reglas.versionNueva(v, instalada: instalada) }
    mira()
    Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { _ in Task { @MainActor in self.mira() } }
  }
  func avisa(_ si: Bool) {
    acepto = si
    D.set(si, forKey: "avisos")
    if si {
      D.removeObject(forKey: "miradaEn")
      mira()
    } else {
      nueva = nil
    }
  }
  /// Pregunta a GitHub a qué página lleva «la última versión». No manda nada de la persona, de sus apps ni de lo que
  /// oye.
  private func mira() {
    guard !mirando, Reglas.tocaMirar(acepto: acepto, ultima: D.object(forKey: "miradaEn") as? Date, ahora: Date())
    else { return }
    mirando = true
    var p = URLRequest(url: Self.pagina, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
    p.httpMethod = "HEAD"
    p.setValue("Matiz", forHTTPHeaderField: "User-Agent")
    Task {
      let r = try? await URLSession(configuration: .ephemeral).data(for: p).1 as? HTTPURLResponse
      mirando = false
      // sin conexión: se intenta de nuevo en una hora
      guard acepto == true, let r, r.statusCode == 200, let u = r.url?.absoluteString else { return }
      D.set(Date(), forKey: "miradaEn")
      D.set(u, forKey: "versionVista")
      nueva = Reglas.versionNueva(u, instalada: instalada)
    }
  }
  func descarga() { NSWorkspace.shared.open(Self.pagina) }
  /// Para el dibujo de muestra.
  func muestra(_ que: String) {
    if que == "pregunta" {
      acepto = nil
    } else {
      acepto = true
      nueva = que.isEmpty ? nil : que
    }
  }
}
/// Pregunta una sola vez si se quiere el aviso, y después dice cuándo hay algo nuevo.
struct LineaNovedades: View {
  @ObservedObject var n: Novedades
  var body: some View {
    if n.acepto == nil {
      caja {
        Text(T("¿Te aviso cuando haya una versión nueva?", "Want to know when there’s a new version?")).font(
          .system(size: 13, weight: .semibold, design: .rounded))
        Text(
          T(
            "Matiz preguntará a GitHub una vez al día. No envía nada tuyo.",
            "Matiz will ask GitHub once a day. It sends nothing about you.")
        ).font(.system(size: 12, design: .rounded)).foregroundStyle(.white.opacity(0.7)).fixedSize(
          horizontal: false, vertical: true)
        HStack(spacing: 8) {
          boton(T("Sí, avísame", "Yes, tell me"), lleno: true) { n.avisa(true) }
          boton(T("No, gracias", "No, thanks")) { n.avisa(false) }
        }
      }
    } else if let v = n.nueva {
      caja {
        HStack {
          Text(T("Hay una versión nueva: \(v)", "New version available: \(v)")).font(
            .system(size: 13, weight: .semibold, design: .rounded)
          ).lineLimit(1)
          Spacer(minLength: 8)
          boton(T("Descargar", "Download"), lleno: true) { n.descarga() }
        }
      }
    }
  }
  private func caja(@ViewBuilder _ c: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 8, content: c).frame(maxWidth: .infinity, alignment: .leading).padding(12)
      .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.white.opacity(0.07)))
  }
  private func boton(_ t: String, lleno: Bool = false, _ a: @escaping () -> Void) -> some View {
    Button(action: a) {
      Text(t).font(.system(size: 12, weight: .semibold, design: .rounded)).foregroundStyle(
        lleno ? Color(red: 0.05, green: 0.07, blue: 0.16) : .white
      ).padding(.horizontal, 12).padding(.vertical, 5).background(
        Capsule().fill(lleno ? Color(red: 0.36, green: 0.92, blue: 0.75) : .white.opacity(0.14))
      ).contentShape(Capsule())
    }.buttonStyle(.plain)
  }
}
