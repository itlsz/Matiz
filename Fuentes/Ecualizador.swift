// El filtro del ecualizador, tal como corre en el hilo de audio.
import Foundation

/// Pasa el sonido de un canal por las cinco barras. Todo vive en memoria reservada de antemano: ni reservas ni bloqueos.
/// La ventana deja cada curva en una ranura nueva y el audio copia la última al empezar un bloque, así nunca lee una a medio escribir.
final class Filtro {
  private static let N = 26, ranuras = 8   // cinco filtros de cinco números y la ganancia previa
  private let entrada: UnsafeMutablePointer<Double>, turno: UnsafeMutablePointer<Int>, k: UnsafeMutablePointer<Double>, meta: UnsafeMutablePointer<Double>, z: UnsafeMutablePointer<Double>
  private let estado: UnsafeMutablePointer<Int>   // 0 no cambia nada, 1 filtra, 2 filtra y se acerca a otra curva
  private var ultima: Curva
  init(_ c: Curva) {
    entrada = .allocate(capacity: Self.N * Self.ranuras); turno = .allocate(capacity: 1); k = .allocate(capacity: Self.N); meta = .allocate(capacity: Self.N); z = .allocate(capacity: 20); estado = .allocate(capacity: 1)
    z.initialize(repeating: 0, count: 20); turno.initialize(to: 0); estado.initialize(to: 0); ultima = c
    let v = c.k + [c.previa]; for i in 0..<Self.N { k[i] = v[i]; meta[i] = v[i]; for r in 0..<Self.ranuras { entrada[r * Self.N + i] = v[i] } }
  }
  deinit { entrada.deallocate(); turno.deallocate(); k.deallocate(); meta.deallocate(); z.deallocate(); estado.deallocate() }
  func pon(_ c: Curva) {
    if c == ultima { return }; ultima = c
    let r = (turno.pointee + 1) % Self.ranuras, v = c.k + [c.previa]; for i in 0..<Self.N { entrada[r * Self.N + i] = v[i] }
    turno.pointee = r
  }

  // MARK: Desde aquí, solo el hilo de audio
  @inline(__always) var activo: Bool { estado.pointee != 0 }
  @inline(__always) func empieza() {
    let e = entrada + turno.pointee * 26; var igual = true, plana = true
    for i in 0..<26 { meta[i] = e[i]; if k[i] != e[i] { igual = false }; if e[i] != (i == 25 || (i % 5 == 0) ? 1 : 0) { plana = false } }
    estado.pointee = !igual ? 2 : plana ? 0 : 1
  }
  /// Cada 16 muestras se acerca un poco a la curva pedida: en unos 30 ms llega, sin clics.
  @inline(__always) func acerca() {
    if estado.pointee != 2 { return }
    var falta = 0.0; for i in 0..<26 { let d = meta[i] - k[i]; k[i] += d * 0.05; falta = max(falta, abs(d)) }
    if falta < 1e-6 { for i in 0..<26 { k[i] = meta[i] } }
  }
  @inline(__always) func pasa(_ l: Float, _ r: Float) -> (Float, Float) {
    if estado.pointee == 0 { return (l, r) }
    return (canal(Double(l), 0), canal(Double(r), 2))
  }
  @inline(__always) private func canal(_ x: Double, _ c: Int) -> Float {
    var x = x * k[25]
    for b in 0..<5 { let f = k + b * 5, w = z + b * 4 + c, y = f[0] * x + w[0]; w[0] = f[1] * x - f[3] * y + w[1]; w[1] = f[2] * x - f[4] * y; x = y }
    return Float(x)
  }
  /// Un dato roto de una app no debe quedarse dando vueltas en el filtro, ni un resto casi nulo gastar procesador.
  @inline(__always) func acaba() { for i in 0..<20 where !z[i].isFinite || abs(z[i]) < 1e-15 { z[i] = 0 } }
}
