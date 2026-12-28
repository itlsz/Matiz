// Matiz: volumen y silencio por aplicación, solo para lo que se oye en esta Mac.
// No graba ni envía audio. Si se cierra o falla, macOS devuelve el sonido normal a cada app.
import AppKit

if CommandLine.arguments.contains(soloPermiso) { exit(estadoPermiso().rawValue) }
setvbuf(stdout, nil, _IOLBF, 0)
let app = NSApplication.shared
let del = MainActor.assumeIsolated { Delegado() }
app.setActivationPolicy(.accessory)
app.delegate = del
app.run()
