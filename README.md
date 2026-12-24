<p align="center"><img src="docs/icono.png" width="136" alt="Icono de Matiz: una M hecha con barras de ecualizador"></p>

<h1 align="center">Matiz</h1>

<p align="center"><strong>Cada app, a su volumen.</strong><br>
Sube, baja o silencia cada aplicación de tu Mac por separado, desde la barra de menú.</p>

<p align="center">
<a href="https://github.com/itlsz/Matiz/releases/latest"><img src="https://img.shields.io/github/v/release/itlsz/Matiz?label=descargar&color=29e0ff" alt="Descargar la última versión"></a>
<img src="https://img.shields.io/badge/macOS-14.4%2B-5c9eff" alt="macOS 14.4 o posterior">
<a href="LICENSE"><img src="https://img.shields.io/badge/licencia-MIT-ff4db8" alt="Licencia MIT"></a>
</p>

<p align="center">Español | <a href="README.en.md">English</a></p>

<p align="center"><img src="docs/ventana.png" width="400" alt="Ventana de Matiz con el volumen de Microsoft Edge, Spotify en silencio y WhatsApp"></p>

**Matiz es gratis y de código abierto.** No tiene versión de pago, cuentas, anuncios ni suscripciones. Puedes usarlo, ver cómo está hecho, cambiarlo y compartirlo.

## Contenido

- [Por qué existe](#por-qué-existe)
- [Qué hace](#qué-hace)
- [Instalación](#instalación)
- [Cómo se usa](#cómo-se-usa)
- [Para quienes transmiten con OBS](#para-quienes-transmiten-con-obs)
- [Privacidad](#privacidad)
- [Preguntas frecuentes](#preguntas-frecuentes)
- [Compilar desde el código](#compilar-desde-el-código)
- [Cómo funciona por dentro](#cómo-funciona-por-dentro)
- [Límites conocidos](#límites-conocidos)
- [Contribuir](#contribuir)
- [Licencia](#licencia)

## Por qué existe

La Mac tiene un solo volumen para todo. Si la música está muy alta y la llamada muy baja, macOS no trae ninguna opción para ajustar cada aplicación por separado.

Hay programas que lo resuelven, pero varios de los más completos son de pago. Pagar por algo tan básico como bajarle el volumen a una sola aplicación no me pareció lo ideal.

La idea surgió mientras preparaba mis transmisiones en directo: quería que el público oyera la música de Spotify **sin tener que oírla yo**, y sin bajar el volumen de toda la Mac. Así nació Matiz, y por eso lo comparto **gratis y con el código abierto**.

El nombre viene de la música, donde los *matices* son los cambios de intensidad, de suave a fuerte. Un matiz también es un tono de color, y aquí cada aplicación tiene el suyo.

## Qué hace

| | |
|---|---|
| **Volumen por aplicación** | Cada una tiene su propio nivel, de 0 a 100. |
| **Silencio con un clic** | Haz clic en el icono de una aplicación para silenciarla o volver a oírla. |
| **Solo lo que suena** | La lista muestra las aplicaciones que están usando el audio, no todas las abiertas. |
| **Barras con vida** | Se mueven con el sonido y usan el color del icono de cada aplicación. |
| **Memoria** | Recuerda el volumen que elegiste para cada aplicación. |
| **Arranque automático** | Puede abrirse solo al encender la Mac. |
| **Compatible con directos** | OBS puede recibir una aplicación aunque tú la tengas en silencio. |
| **Dos idiomas** | Español e inglés, según el idioma de tu Mac. |

No instala controladores ni extensiones del sistema.

## Instalación

**Necesitas** macOS 14.4 o posterior, en una Mac con Apple Silicon o Intel.

1. Descarga `Matiz.dmg` desde la [última versión](https://github.com/itlsz/Matiz/releases/latest).
2. Ábrelo y arrastra **Matiz** a **Aplicaciones**.
3. Abre Matiz desde Aplicaciones. La primera vez, macOS lo bloqueará porque no está notarizado por Apple.
4. Ve a **Ajustes del Sistema → Privacidad y seguridad**, baja hasta el aviso sobre Matiz y pulsa **Abrir igualmente**.
5. Cuando macOS pida permiso para grabar el audio del sistema, pulsa **Permitir**.

La **M** de Matiz aparecerá en la barra de menú, arriba a la derecha.

> **¿Por qué pide grabar el audio?** Es el permiso que macOS exige para que una aplicación pueda modificar el sonido de otra. Matiz no guarda ninguna grabación. Más detalles en [Privacidad](#privacidad).

### Desinstalar

Haz clic derecho en la **M**, elige **Salir de Matiz** y mueve la aplicación a la Papelera.

## Cómo se usa

| Para | Haz esto |
|---|---|
| Abrir o cerrar la ventana | Clic en la **M** de la barra de menú |
| Cambiar el volumen | Arrastra sobre las barras de la aplicación |
| Silenciar o volver a oír | Clic en el icono de la aplicación |
| Abrir Matiz al encender la Mac | Botón de encendido, arriba a la derecha. En verde está activado |
| Salir | Clic derecho en la **M** → **Salir de Matiz** |

Si una aplicación no aparece, reproduce algo en ella. Permanece en la lista hasta un minuto después de dejar de sonar.

Al salir de Matiz, todas las aplicaciones vuelven a su volumen normal.

## Para quienes transmiten con OBS

Con Matiz puedes poner música para tu público sin oírla tú:

1. En OBS, agrega una fuente **Captura de audio de macOS**.
2. Elige la captura de una aplicación y selecciona Spotify.
3. En Matiz, haz clic en el icono de Spotify para silenciarlo.

Tú dejas de oírlo y OBS lo sigue recibiendo.

**Ten en cuenta:**

- Mientras OBS está abierto, el sonido de Spotify pasa siempre por Matiz, incluso al 100. Así llega a OBS con un nivel constante aunque cambies el volumen de tu Mac.
- La primera vez, la música puede llegar a OBS más fuerte que antes. Ajusta el volumen de esa fuente en OBS.
- Matiz nunca modifica el sonido de OBS ni de TikTok LIVE Studio.
- Haz una prueba antes de salir en directo.

## Privacidad

- El audio se procesa en tu Mac y en el momento.
- Matiz **no graba, no guarda y no envía** audio.
- No se conecta a internet ni recopila estadísticas.
- Solo guarda en tu Mac el volumen que elegiste para cada aplicación.

No tienes que creerlo sin más: todo el programa está en [`Fuentes/main.swift`](Fuentes/main.swift).

## Preguntas frecuentes

**¿De verdad es gratis?**
Sí, sin límites de tiempo ni funciones bloqueadas.

**¿Es la única opción gratuita?**
No. Existen otros proyectos abiertos, como [FineTune](https://github.com/ronitsingh10/FineTune) y [Background Music](https://github.com/kyleneideck/BackgroundMusic). Matiz busca ser sencillo y llevarse bien con los directos.

**Una aplicación dejó de oírse. ¿Qué hago?**
Comprueba que no esté en silencio en Matiz. Si sigue igual, revisa el permiso en **Ajustes del Sistema → Privacidad y seguridad**, en la sección de grabación de audio del sistema. Si sales de Matiz, el sonido vuelve a la normalidad.

**¿Puedo subir una aplicación por encima del 100?**
No. El 100 es el volumen original de la aplicación.

**¿Puedo ajustar cada pestaña del navegador?**
No. El navegador completo comparte un solo volumen.

**¿Por qué macOS dice que no puede verificar la aplicación?**
Porque notarizarla requiere una cuenta de desarrollador de Apple, que es de pago. Si lo prefieres, puedes revisar el código y [compilarla tú](#compilar-desde-el-código).

## Compilar desde el código

Solo necesitas las herramientas de línea de comandos de Xcode:

```bash
xcode-select --install
```

Después:

```bash
git clone https://github.com/itlsz/Matiz.git
cd Matiz
./construir.sh
```

La aplicación queda en `construido/Matiz.app`. Para crear también el instalador:

```bash
./construir.sh dmg
```

El resultado funciona en Apple Silicon e Intel. La firma es local; si tienes un certificado, indícalo en la variable `FIRMA`. Al cambiar la firma, macOS puede volver a pedir el permiso de audio.

## Cómo funciona por dentro

Matiz está escrito en Swift, con SwiftUI para la ventana y Core Audio para el sonido. No usa bibliotecas externas.

```mermaid
flowchart LR
  A[Aplicación] -->|Core Audio desvía su sonido| B[Matiz]
  B -->|con el volumen elegido| C[Altavoces o audífonos]
  A -.->|captura de audio de macOS| D[OBS]
```

1. Cada dos segundos revisa qué aplicaciones están usando el audio.
2. Al ajustar una, crea un *process tap*: una vía de Core Audio que recibe el sonido de esa aplicación y evita que salga directamente.
3. Matiz aplica el volumen elegido y envía el resultado a la salida de la Mac.
4. Las aplicaciones al 100 no se intervienen, salvo Spotify cuando OBS está abierto.

| Archivo | Contenido |
|---|---|
| [`Fuentes/main.swift`](Fuentes/main.swift) | Toda la aplicación |
| [`Recursos/`](Recursos) | Icono, `Info.plist` y textos del permiso |
| [`herramientas/icono.swift`](herramientas/icono.swift) | Dibuja el icono |
| [`construir.sh`](construir.sh) | Compila, firma y crea el instalador |

Para proteger otra aplicación o mantenerla siempre dentro de Matiz mientras usas OBS, edita las listas `intocables` y `conOBS` de `main.swift`.

## Límites conocidos

- Todavía no se ha probado en una Mac con Intel.
- El sonido de las aplicaciones ajustadas sale en estéreo.
- Algunas aplicaciones mantienen el audio abierto y aparecen aunque no se oigan.
- No permite elegir una salida distinta para cada aplicación.

## Contribuir

Las ideas, los errores y las mejoras son bienvenidos.

- **¿Encontraste un error?** Abre un [issue](https://github.com/itlsz/Matiz/issues) con tu versión de macOS, el modelo de tu Mac y los pasos para repetirlo.
- **¿Quieres mejorar el código?** Haz un *fork*, crea una rama y envía un *pull request*. Explica qué cambia y cómo lo probaste.
- **¿Tienes una Mac con Intel?** Contar si te funciona ya es una gran ayuda.

Si Matiz te sirve, deja una estrella en el repositorio para que más personas lo encuentren.

## Licencia

Creado por [iTLSZ](https://github.com/iTLSZ) y publicado con la [licencia MIT](LICENSE): puedes usarlo, modificarlo y compartirlo, incluso en proyectos comerciales, conservando el aviso de licencia.

Matiz no está afiliado a Apple, OBS, Spotify, TikTok, Microsoft ni WhatsApp. Sus nombres e iconos pertenecen a sus dueños.
