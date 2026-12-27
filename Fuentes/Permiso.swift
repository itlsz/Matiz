// El permiso para capturar el audio del sistema.
import Foundation

/// Apple no ofrece una forma pública de consultarlo. Se busca con `dlsym`: si falta, Matiz deduce el permiso por el sonido que llega.
private let consultaTCC: (@convention(c) (CFString, CFDictionary?) -> Int32)? = {
  guard let h = dlopen("/System/Library/PrivateFrameworks/TCC.framework/TCC", RTLD_NOW), let f = dlsym(h, "TCCAccessPreflight") else { return nil }
  return unsafeBitCast(f, to: (@convention(c) (CFString, CFDictionary?) -> Int32).self)
}()
func estadoPermiso() -> EstadoPermiso {
  guard let f = consultaTCC else { return .desconocido }
  switch f("kTCCServiceAudioCapture" as CFString, nil) {
  case 0: return .concedido
  case 1: return .negado
  case 2: return .sinPreguntar
  default: return .desconocido
  }
}
