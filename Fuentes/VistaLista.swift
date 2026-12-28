// La lista cuando no cabe: en vez de la barra de macOS, una rayita de color por cada app.
import SwiftUI

private final class Avance: ObservableObject {
  @Published var y = 0.0
  @Published var total = 1.0
}
struct ListaLarga: View {
  @ObservedObject var m: Mezcla
  let alto: Double
  @StateObject private var a = Avance()
  @Environment(\.accessibilityReduceMotion) private var quieta
  private var falta: Double { max(0, a.total - alto - a.y) }
  var body: some View {
    ScrollViewReader { s in
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          ForEach(m.apps) { f in
            Fila(f: f, m: m).id(f.id).scrollTransition(.interactive) { [quieta] v, p in
              v.opacity(p.isIdentity ? 1 : 0.35).scaleEffect(p.isIdentity || quieta ? 1 : 0.94)
            }
          }
        }
        .background(
          GeometryReader { g in
            let r = g.frame(in: .named("lista"))
            Color.clear.onAppear {
              a.y = -r.minY
              a.total = r.height
            }.onChange(of: r) {
              a.y = -r.minY
              a.total = r.height
            }
          })
      }
      .coordinateSpace(name: "lista").scrollIndicators(.never).frame(height: alto)
      // los bordes se desvanecen solo si queda algo por ver de ese lado
      .mask {
        VStack(spacing: 0) {
          LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(
            height: min(28, max(0, a.y)))
          Color.black
          LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: min(28, falta))
        }
      }
      .overlay(alignment: .trailing) {
        Rayitas(apps: m.apps, y: a.y, total: a.total, alto: alto, quieta: quieta) { id in
          withAnimation(quieta ? nil : .easeOut(duration: 0.2)) { s.scrollTo(id, anchor: .center) }
        }.offset(x: 17.5)
      }
    }
  }
}
/// Largas y encendidas, las apps que se ven; cortas, las demás. Un clic o arrastrar lleva hasta ellas.
private struct Rayitas: View {
  let apps: [Ficha], y: Double, total: Double, alto: Double, quieta: Bool, ve: (String) -> Void
  private let hueco = 5.0, corta = 7.0
  private var ven: [Bool] {
    let paso = (total + 18) / Double(max(1, apps.count))
    return apps.indices.map {
      let c = (Double($0) + 0.5) * paso - 9
      return c > y && c < y + alto
    }
  }
  private var larga: Double {
    let n = Double(max(1, apps.count))
    return max(corta, min(24, (alto - n * hueco) / n))
  }
  var body: some View {
    let ven = ven
    VStack(spacing: hueco) {
      ForEach(Array(apps.enumerated()), id: \.element.id) { x in raya(x.element, ven[x.offset]) }
    }
    .animation(quieta ? nil : .spring(duration: 0.3), value: ven)
    .padding(.horizontal, 6)
    .overlay {
      GeometryReader { g in
        Color.clear.contentShape(Rectangle()).gesture(
          DragGesture(minimumDistance: 0).onChanged { lleva($0.location.y / g.size.height) })
      }
    }
    .accessibilityHidden(true)  // VoiceOver ya recorre la lista
  }
  private func raya(_ f: Ficha, _ v: Bool) -> some View {
    Capsule().fill((f.mudo ? Color.white.opacity(0.5) : f.color).opacity(v ? 1 : 0.35)).frame(
      width: 5, height: v ? larga : corta)
  }
  private func lleva(_ q: Double) {
    if !apps.isEmpty { ve(apps[min(apps.count - 1, max(0, Int(q * Double(apps.count))))].id) }
  }
}
