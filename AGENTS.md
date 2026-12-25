# Matiz

Contexto del proyecto para quien vaya a modificarlo, sea una persona o un asistente de código.

## Qué es

App gratuita para macOS que da un volumen propio a cada aplicación desde la barra de menú. Está hecha con Swift, SwiftUI, AppKit y Core Audio, sin bibliotecas externas. Requiere macOS 14.4 o posterior.

La idea es que sea sencilla: abrir, arrastrar y listo. Antes de agregar un ajuste o un botón, comprueba que haga falta.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `Fuentes/main.swift` | Toda la aplicación |
| `Recursos/` | `Info.plist`, icono y texto del permiso de audio en español e inglés |
| `construir.sh` | Compila para Apple Silicon e Intel, firma y, si se pide, crea el instalador |
| `herramientas/` | Dibujan el icono y las imágenes del README |
| `docs/` | Imágenes del README en español e inglés |
| `construido/` | Resultado de compilar. Git lo ignora |

Dentro de `main.swift`, en orden:

1. **Lecturas de Core Audio.** `procesos()` lista los procesos con audio y `appDe()` averigua a qué app pertenece cada uno.
2. **`Canal`.** Captura una app con un *process tap*, silencia su salida original y la reproduce con otra ganancia.
3. **`Mezcla`.** Guarda el estado, decide qué apps necesitan canal y recuerda sus volúmenes en `UserDefaults`.
4. **Ventanita.** Las vistas de SwiftUI: `Rampa`, `Fila` y `Panel`.
5. **`Delegado`.** El icono de la barra de menú y la ventana.

## Cómo funciona

- `revisa()` se ejecuta cada 2 segundos y cuando cambian los procesos con audio o la salida predeterminada.
- Una app al 100 % no se interviene: no tiene canal y suena como siempre.
- Con menos volumen o en silencio se crea un `Canal`. El silencio es ganancia 0 por la misma vía.
- La ganancia es el cuadrado de la posición de la barra, para que el cambio se perciba parejo.
- Si cambian los procesos de la app o la salida de audio, su canal se rehace.
- Si Matiz se cierra, macOS devuelve el sonido normal a cada app.

### De qué app es cada proceso

Muchas apps no suenan desde su propio proceso. `appDe()` lo resuelve en este orden:

1. La ruta contiene `.app/`: es esa app. Cubre los ayudantes internos de los navegadores.
2. La ruta está en `servicios`: servicios del sistema que no dicen para quién suenan. `avconferenced` lleva el audio de FaceTime.
3. La app responsable según macOS, con `responsibility_get_pid_responsible_for_pid`. Cubre las que usan WebKit, como Safari.

La función del punto 3 no está documentada por Apple. Por eso se busca con `dlsym`: si falta en alguna versión de macOS, Matiz sigue funcionando sin ella.

Si una app suena y no aparece en la lista, empieza por aquí: mira qué proceso emite el sonido y cuál es su ruta.

## Reglas que no se deben romper

- **Privacidad.** Matiz no graba, no guarda ni envía audio, y no se conecta a internet.
- **`intocables`.** OBS, TikTok LIVE Studio y el propio Matiz nunca se intervienen: el sonido del directo pasa por ellos.
- **`conOBS`.** Con OBS abierto, Spotify pasa siempre por Matiz, incluso al 100 %, para que llegue al directo con un nivel constante.
- **Bloque de audio en tiempo real.** El código que recibe `AudioDeviceCreateIOProcIDWithBlock` no debe reservar memoria, usar bloqueos, escribir archivos ni tocar la interfaz.
- **Entradas del dispositivo.** La app capturada es siempre la última entrada. Las anteriores pueden ser el micrófono y no se tocan.
- **Dos idiomas.** Todo texto visible usa `T("español", "inglés")`. Si cambias `README.md`, cambia también `README.en.md`.
- **Sin dependencias externas.**

## Compilar y probar

Hacen falta las herramientas de Xcode (`xcode-select --install`).

```bash
./construir.sh        # construido/Matiz.app
./construir.sh dmg    # también construido/Matiz.dmg
```

No hay pruebas automáticas. Variables de entorno útiles al ejecutar `construido/Matiz.app/Contents/MacOS/matiz`:

| Variable | Efecto |
| --- | --- |
| `REGISTRO=1` | Muestra en la terminal las apps detectadas, su volumen y si llega sonido |
| `IDIOMA=en` | Fuerza el idioma de la interfaz |
| `FOTO=/ruta/imagen.png` | Dibuja la ventana con datos de muestra y termina, sin tocar el audio |

Cierra la copia instalada antes de ejecutar otra: dos a la vez capturarían las mismas apps.

Después de un cambio de audio, comprueba a mano:

- Bajar, silenciar y devolver al 100 % una app normal, un navegador y Safari.
- FaceTime durante una llamada, y que la otra persona no oiga eco al usar altavoces.
- Cambiar de salida de audio y despertar la Mac mientras algo suena.
- Con OBS abierto, que la música siga llegando al directo.

La firma es local (`FIRMA` permite indicar otra). Al instalar una compilación nueva, macOS puede volver a pedir el permiso de grabación de audio del sistema. Sin él, una app con el volumen bajado se queda en silencio.

## Límites conocidos

- No sube una app por encima de su volumen original.
- No separa las pestañas de un navegador.
- Las apps ajustadas suenan en estéreo y por la salida predeterminada.
- FaceTime ya se detecta, pero falta confirmar en una llamada que baje el volumen y que no haya eco con altavoces.
- No se ha probado en una Mac con Intel.

## Estilo

- Nombres, comentarios, documentación y commits en español.
- Código compacto, con comentarios solo donde el motivo no sea evidente.
- Commits cortos que digan qué cambia para quien usa la app. Van solo a nombre de quien mantiene el proyecto, sin líneas de coautoría ni menciones a herramientas.

## Publicar una versión

1. Sube `CFBundleShortVersionString` y `CFBundleVersion` en `Recursos/Info.plist`.
2. Compila con `./construir.sh dmg` y prueba esa misma compilación.
3. Crea la etiqueta `vX.Y` y publica `construido/Matiz.dmg` en GitHub Releases. El README enlaza a la última versión.
