<p align="center"><img src="docs/portada.svg" width="100%" alt="Matiz. Cada app, a su volumen. Gratis y de código abierto para macOS"></p>

<p align="center">
<a href="https://github.com/itlsz/Matiz/releases/latest"><img src="https://img.shields.io/github/v/release/itlsz/Matiz?style=for-the-badge&label=Descargar&labelColor=1b1840&color=29b6e0" alt="Descargar la última versión"></a>
<img src="https://img.shields.io/badge/macOS-14.4%2B-5c7dff?style=for-the-badge&labelColor=1b1840" alt="macOS 14.4 o posterior">
<a href="LICENSE"><img src="https://img.shields.io/badge/Licencia-MIT-d63f9c?style=for-the-badge&labelColor=1b1840" alt="Licencia MIT"></a>
</p>

<p align="center"><a href="#para-qué-sirve">Para qué sirve</a> | <a href="#instalación">Instalar</a> | <a href="#cómo-se-usa">Usar</a> | <a href="#si-transmites-en-directo">Directos</a> | <a href="#privacidad">Privacidad</a> | <a href="#preguntas-frecuentes">Preguntas</a> | <a href="#contribuir">Contribuir</a> | <a href="README.en.md">English</a></p>

La música tapa la videollamada. El juego no te deja oír a tus amigos. El navegador suena más fuerte que todo lo demás. Y tu Mac tiene **un solo volumen para todo**.

**Matiz le da a cada aplicación el suyo.** Vive en la barra de menú, se abre con un clic y no cuesta nada: es **gratis y de código abierto**, sin versión de pago, cuentas, anuncios ni suscripciones.

## Así se ve

<img align="right" src="docs/ventana.png" width="390" alt="Ventana de Matiz: Microsoft Edge al 64, Spotify en silencio y WhatsApp al 100">

**Arrastra** sobre las barras y cambias el volumen.

**Haz clic** en el icono de la app y la silencias.

**Mira** cómo las barras se mueven con el sonido, cada una con el color de su aplicación.

Solo aparecen las apps que están usando el audio, y Matiz recuerda el volumen que elegiste para cada una.

<br clear="both">

## Para qué sirve

| Cuando… | Con Matiz |
|---|---|
| **Estás en una videollamada** | Bajas la música y sigues oyendo bien a los demás |
| **Trabajas o estudias** | Dejas tu música suave y silencias la aplicación que te distrae |
| **Juegas con amigos** | Bajas el juego y oyes mejor el chat de voz |
| **Ves un video o una clase** | Silencias lo demás sin cerrar nada |
| **Una aplicación suena demasiado fuerte** | La bajas una vez y Matiz lo recuerda |
| **Transmites en directo** | Pones música para tu público sin tener que oírla |

## Por qué existe

macOS no trae ninguna opción para ajustar el volumen de cada aplicación. Hay programas que lo resuelven, pero varios de los más completos son de pago, y pagar por algo tan básico no me pareció lo ideal.

A mí me hizo falta silenciar una sola aplicación sin bajar toda la Mac. Hice Matiz para resolverlo y lo comparto para que cualquiera, lo use para lo que lo use, lo tenga **gratis**, vea cómo está hecho y pueda mejorarlo.

> En música, los **matices** son los cambios de intensidad, de suave a fuerte. Un **matiz** también es un tono de color. Aquí cada aplicación tiene los dos.

## Instalación

Necesitas **macOS 14.4 o posterior**, en una Mac con Apple Silicon o Intel.

1. **[Descarga Matiz](https://github.com/itlsz/Matiz/releases/latest)**, abre `Matiz.dmg` y arrastra la app a **Aplicaciones**.
2. **Ábrela.** macOS la bloqueará la primera vez porque no está notarizada por Apple.
3. Ve a **Ajustes del Sistema → Privacidad y seguridad**, baja hasta el aviso sobre Matiz y pulsa **Abrir igualmente**.
4. Pulsa **Permitir** cuando pida grabar el audio del sistema.

Busca la **M** en la barra de menú, arriba a la derecha. Ya está.

> [!NOTE]
> **¿Por qué pide grabar el audio?** Es el permiso que macOS exige para cambiar el sonido de otra aplicación. Matiz no guarda ninguna grabación.

## Cómo se usa

| Quiero… | Hago esto |
|---|---|
| Abrir o cerrar la ventana | Clic en la **M** de la barra de menú |
| Cambiar el volumen | Arrastrar sobre las barras |
| Silenciar o volver a oír | Clic en el icono de la aplicación |
| Que se abra al encender la Mac | Botón de encendido, arriba a la derecha (verde es activado) |
| Salir | Clic derecho en la **M** → **Salir de Matiz** |

Al salir, todas las aplicaciones vuelven a su volumen normal. Matiz está en español e inglés, según el idioma de tu Mac.

## Si transmites en directo

<p align="center"><img src="docs/directo.svg" width="100%" alt="Tú: Spotify en silencio en tu Mac. Tu público: la música sigue en el directo"></p>

¿Transmites con OBS? Silencia Spotify en tu Mac y **OBS lo sigue recibiendo**. Tu público oye la música; tú, solo lo que necesitas.

1. En OBS, agrega una fuente **Captura de audio de macOS**, elige la captura de una aplicación y selecciona Spotify.
2. En Matiz, haz clic en el icono de Spotify.

> [!TIP]
> La primera vez, la música puede llegar a OBS más fuerte que antes. Ajusta esa fuente en OBS y haz una prueba antes de salir en directo.

Mientras OBS está abierto, Spotify pasa siempre por Matiz para que su nivel sea constante aunque cambies el volumen de la Mac. Matiz nunca modifica el sonido de OBS ni de TikTok LIVE Studio.

## Privacidad

**Tu audio no sale de tu Mac.** Se procesa en el momento: Matiz no lo graba, no lo guarda y no lo envía. Tampoco se conecta a internet ni recopila estadísticas. Lo único que guarda, en tu propia Mac, son tus ajustes.

No tienes que creerlo sin más: todo el programa está en [un solo archivo](Fuentes/main.swift).

## Preguntas frecuentes

<details>
<summary><strong>¿De verdad es gratis?</strong></summary>

Sí, sin límites de tiempo ni funciones bloqueadas.
</details>

<details>
<summary><strong>No veo una aplicación en la lista</strong></summary>

Reproduce algo en ella. Aparece al usar el audio y permanece hasta un minuto después de dejar de sonar.
</details>

<details>
<summary><strong>Una aplicación dejó de oírse</strong></summary>

Comprueba que no esté en silencio en Matiz. Si sigue igual, revisa el permiso en **Ajustes del Sistema → Privacidad y seguridad**, en la sección de grabación de audio del sistema. Al salir de Matiz, el sonido vuelve a la normalidad.
</details>

<details>
<summary><strong>¿Puedo pasar del 100 o ajustar cada pestaña del navegador?</strong></summary>

No. El 100 es el volumen original de la aplicación, y todo el navegador comparte un solo volumen.
</details>

<details>
<summary><strong>¿Por qué macOS dice que no puede verificarla?</strong></summary>

Porque notarizarla requiere una cuenta de desarrollador de Apple, que es de pago. Si lo prefieres, revisa el código y [compílala tú](#para-desarrolladores).
</details>

<details>
<summary><strong>¿Es la única opción gratuita?</strong></summary>

No. También existen [FineTune](https://github.com/ronitsingh10/FineTune) y [Background Music](https://github.com/kyleneideck/BackgroundMusic), ambos de código abierto. Matiz busca ser el más sencillo de usar: abrir, arrastrar y listo.
</details>

<details>
<summary><strong>¿Cómo la desinstalo?</strong></summary>

Haz clic derecho en la **M**, elige **Salir de Matiz** y mueve la aplicación a la Papelera. No instala controladores ni extensiones del sistema.
</details>

### Límites conocidos

- Todavía no se ha probado en una Mac con Intel.
- El sonido de las aplicaciones ajustadas sale en estéreo.
- Algunas aplicaciones mantienen el audio abierto y aparecen aunque no se oigan.
- No permite elegir una salida distinta para cada aplicación.

## Para desarrolladores

Swift, SwiftUI y Core Audio, sin bibliotecas externas. Solo necesitas las herramientas de Xcode (`xcode-select --install`):

```bash
git clone https://github.com/itlsz/Matiz.git
cd Matiz
./construir.sh        # crea construido/Matiz.app
./construir.sh dmg    # crea también el instalador
```

<details>
<summary><strong>Cómo funciona por dentro</strong></summary>

```mermaid
flowchart LR
  A[Aplicación] -->|Core Audio desvía su sonido| B[Matiz]
  B -->|con el volumen elegido| C[Altavoces o audífonos]
  A -.->|captura de audio de macOS| D[OBS]
```

1. Cada dos segundos revisa qué aplicaciones están usando el audio.
2. Al ajustar una, crea un *process tap*: una vía de Core Audio que recibe su sonido y evita que salga directamente.
3. Aplica el volumen elegido y envía el resultado a la salida de la Mac.
4. Las aplicaciones al 100 no se intervienen, salvo Spotify cuando OBS está abierto.

| Archivo | Contenido |
|---|---|
| [`Fuentes/main.swift`](Fuentes/main.swift) | Toda la aplicación |
| [`Recursos/`](Recursos) | Icono, `Info.plist` y textos del permiso |
| [`herramientas/`](herramientas) | Dibujan el icono y las imágenes de esta página |
| [`construir.sh`](construir.sh) | Compila, firma y crea el instalador |

Para proteger otra aplicación o mantenerla siempre dentro de Matiz mientras usas OBS, edita las listas `intocables` y `conOBS` de `main.swift`. La firma es local; si tienes un certificado, indícalo en la variable `FIRMA`.
</details>

## Contribuir

No hace falta saber programar para ayudar.

- **Cuenta qué falló o qué te gustaría.** Abre un [issue](https://github.com/itlsz/Matiz/issues), que es un mensaje público del proyecto. Si es un error, incluye tu versión de macOS, el modelo de tu Mac y los pasos para repetirlo.
- **Prueba Matiz en una Mac con Intel** y cuéntame si funciona. Es justo lo que falta por comprobar.
- **Mejora el código.** Haz un *fork* (tu propia copia del proyecto), cambia lo que quieras y envía un *pull request* (la propuesta para sumar tu cambio). La reviso antes de incorporarla.

¿Te sirvió? **Deja una estrella** arriba a la derecha y ayudas a que más personas lo encuentren.

## Licencia

Creado por [iTLSZ](https://github.com/itlsz) con [licencia MIT](LICENSE): úsalo, modifícalo y compártelo, incluso en proyectos comerciales, conservando el aviso de licencia.

<sub>Matiz no está afiliado a Apple, OBS, Spotify, TikTok, Microsoft ni WhatsApp. Sus nombres e iconos pertenecen a sus dueños.</sub>
