// Comprueba las decisiones de Reglas.swift. Uso: ./probar.sh
import Foundation

var fallas = 0
func espera(_ ok: Bool, _ que: String) { print(ok ? "  bien  \(que)" : "  MAL   \(que)"); if !ok { fallas += 1 } }
func casi(_ a: Float, _ b: Float) -> Bool { abs(a - b) < 0.0001 }

espera(Reglas.ganancia(vol: 1, refuerzo: 1, mudo: false) == 1, "al 100 % no cambia el sonido")
espera(casi(Reglas.ganancia(vol: 0.5, refuerzo: 1, mudo: false), 0.25), "media barra es un cuarto de ganancia")
espera(Reglas.ganancia(vol: 1, refuerzo: 2, mudo: true) == 0, "el silencio gana al refuerzo")
espera(Reglas.ganancia(vol: 3, refuerzo: 9, mudo: false) == 2, "la ganancia nunca pasa de 2")
espera(Reglas.ganancia(vol: -1, refuerzo: 1, mudo: false) == 0, "un volumen negativo es silencio")

espera(!Reglas.necesitaCanal(vol: 1, refuerzo: 1, mudo: false, fija: false), "una app al 100 % no se interviene")
espera(Reglas.necesitaCanal(vol: 1, refuerzo: 1.5, mudo: false, fija: false), "una app reforzada sí")
espera(Reglas.necesitaCanal(vol: 1, refuerzo: 1, mudo: false, fija: true), "Spotify con OBS también")

espera(Reglas.limita(0.5) == 0.5 && Reglas.limita(-0.8) == -0.8, "por debajo de 0,8 el limitador no toca nada")
var antes: Float = 0, sube = true, cabe = true
for i in 0...400 { let y = Reglas.limita(Float(i) / 100); if y < antes { sube = false }; if y > 1 { cabe = false }; antes = y }
espera(sube && cabe, "el limitador siempre sube y nunca pasa de 1")
espera(casi(Reglas.limita(-1.7), -Reglas.limita(1.7)), "el limitador trata igual los dos lados de la onda")

espera(Reglas.reintento(fallos: 1) == 2 && Reglas.reintento(fallos: 3) == 8 && Reglas.reintento(fallos: 50) == 60, "los reintentos se espacian hasta 60 s")

espera(!Reglas.faltaPermiso(.concedido, recibio: false, revisionesEnSilencio: 99), "con permiso, una app en pausa no da aviso")
espera(!Reglas.faltaPermiso(.desconocido, recibio: true, revisionesEnSilencio: 99), "si ya llegó sonido, no da aviso")
espera(Reglas.faltaPermiso(.negado, recibio: false, revisionesEnSilencio: 0), "sin permiso avisa enseguida")
espera(Reglas.faltaPermiso(.desconocido, recibio: false, revisionesEnSilencio: 5), "si no se puede saber, avisa tras 5 revisiones")

espera(Reglas.momento(transmitiendo: true, enLlamada: true, activados: true) == .normal, "Discord con OBS abierto no baja la música")
espera(Reglas.momento(transmitiendo: false, enLlamada: true, activados: true) == .llamada, "el micrófono en uso es una llamada")
espera(Reglas.momento(transmitiendo: false, enLlamada: true, activados: false) == .normal, "si no se activa, una llamada no cambia nada")
espera(Reglas.volumen(normal: 0.8, propio: nil, baja: true) == 0.4, "en llamada lo demás baja a la mitad")
espera(Reglas.volumen(normal: 0.8, propio: 0.9, baja: true) == 0.9, "lo que elijas en la llamada manda")
espera(Reglas.sigueLaLlamada(segundosSinMicrofono: 3) && !Reglas.sigueLaLlamada(segundosSinMicrofono: 9), "silenciar el micrófono un instante no termina la llamada")
espera(Reglas.clave("vol", "com.spotify.client", .normal) == "vol.com.spotify.client", "se conservan los volúmenes de la versión 1.2")
espera(Reglas.clave("vol", "a", .llamada) != Reglas.clave("vol", "a", .normal), "las llamadas guardan sus volúmenes aparte")
espera(Reglas.esAjuste("vol@llamada.a") && Reglas.esAjuste("mudo.a") && !Reglas.esAjuste("volumenDeOtro") && !Reglas.esAjuste("momentos"), "devolver todo al 100 % solo borra ajustes de volumen")
espera(!Reglas.seBorra("mudo.captura:Elgato") && !Reglas.seBorra("mudo@llamada.captura:Elgato") && Reglas.seBorra("vol.captura:Elgato") && Reglas.seBorra("mudo.com.spotify.client"), "devolver todo al 100 % no apaga la consola")
espera(Reglas.descansa(callada: 90, sinTocar: 90) && !Reglas.descansa(callada: 5, sinTocar: 900) && !Reglas.descansa(callada: 900, sinTocar: 5), "un canal solo descansa si la app calla y nadie usa la Mac")

print(fallas == 0 ? "Todo bien." : "\(fallas) comprobaciones fallaron."); exit(fallas == 0 ? 0 : 1)
