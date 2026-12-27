// Las decisiones de Matiz que no dependen de macOS. Se comprueban con ./probar.sh
import Foundation

enum EstadoPermiso: Int32 { case concedido, negado, sinPreguntar, desconocido }

/// Así empieza el identificador de una capturadora de video.
let deCaptura = "captura:"

enum Reglas {
  static let refuerzos = [1.0, 1.5, 2.0]

  /// El cuadrado de la barra hace que el cambio se perciba parejo.
  static func ganancia(vol: Double, refuerzo: Double, mudo: Bool) -> Float {
    if mudo { return 0 }
    let v = min(1, max(0, vol)), f = min(2, max(1, refuerzo))
    return Float(v * v * f)
  }
  /// Una app al 100 %, sin refuerzo ni rebaja, suena como siempre: no se interviene.
  static func necesitaCanal(vol: Double, refuerzo: Double, mudo: Bool, fija: Bool) -> Bool {
    mudo || fija || vol < 0.995 || refuerzo > 1
  }
  /// Redondea los picos al reforzar, para que no crujan. Por debajo de 0,8 no cambia nada.
  @inline(__always) static func limita(_ x: Float) -> Float {
    let m = abs(x); if m <= 0.8 { return x }
    let e = (m - 0.8) / 0.2, y = 0.8 + 0.2 * (e / (1 + e))
    return x < 0 ? -y : y
  }
  /// Segundos hasta volver a intentar un canal que falló: 2, 4, 8… y como mucho 60.
  static func reintento(fallos: Int) -> TimeInterval { min(60, pow(2, Double(max(1, min(fallos, 6))))) }
  /// Un canal descansa cuando su app lleva un minuto callada y nadie usa la Mac: así puede dormirse sola.
  static func descansa(callada: TimeInterval, sinTocar: TimeInterval) -> Bool { callada >= 60 && sinTocar >= 60 }
  /// Sin permiso macOS entrega silencio, pero una app en pausa también. Solo se avisa cuando no hay otra explicación.
  static func faltaPermiso(_ e: EstadoPermiso, recibio: Bool, revisionesEnSilencio: Int) -> Bool {
    if recibio || e == .concedido { return false }
    return e == .negado || revisionesEnSilencio >= 5
  }
  /// Dónde se guarda cada ajuste: las mismas claves desde la versión 1.0.
  static func clave(_ campo: String, _ id: String) -> String { "\(campo).\(id)" }
  /// Lo que borra «Devolver todo al 100 %». Una consola encendida o callada se queda como estaba.
  static func seBorra(_ clave: String) -> Bool { esAjuste(clave) && !clave.hasPrefix("mudo." + deCaptura) }
  static func esAjuste(_ clave: String) -> Bool { ["vol", "mudo", "refuerzo"].contains { clave.hasPrefix($0 + ".") } }
}
