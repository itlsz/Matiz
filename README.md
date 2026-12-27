<p align="center"><img src="docs/portada.svg" width="100%" alt="Matiz. Cada app, a su volumen. Gratis y de código abierto para macOS"></p>

<p align="center">
<a href="https://github.com/itlsz/Matiz/releases/latest"><img src="https://img.shields.io/github/v/release/itlsz/Matiz?style=for-the-badge&label=Descargar&labelColor=1b1840&color=29b6e0" alt="Descargar la última versión"></a>
<img src="https://img.shields.io/badge/macOS-14.4%2B-5c7dff?style=for-the-badge&labelColor=1b1840" alt="macOS 14.4 o posterior">
<a href="LICENSE"><img src="https://img.shields.io/badge/Licencia-MIT-d63f9c?style=for-the-badge&labelColor=1b1840" alt="Licencia MIT"></a>
</p>

<p align="center">Español | <a href="README.en.md">English</a></p>

Tu Mac tiene un solo volumen para todo. **Matiz le da uno a cada aplicación**, desde la barra de menú.

## Un volumen para cada momento

<img src="docs/usos.svg" width="100%" alt="En una videollamada, bajas la música y no las voces. Jugando con amigos, oyes a tu equipo y no solo el juego. Estudiando o trabajando, música suave y sin distracciones. Viendo una película, lo demás se calla sin cerrarlo.">

## Así de fácil

<img src="docs/ventana.svg" width="100%" alt="La ventana de Matiz. El botón de encendido hace que se abra al encender la Mac. Arrastra sobre las barras para cambiar el volumen. Haz clic en el icono de una app para silenciarla o volver a oírla.">

Haz clic en la **M** de la barra de menú para abrir o cerrar la ventana. Verás las aplicaciones abiertas que pueden sonar, y Matiz recordará el volumen de cada una.

**Clic derecho en una app** para reforzarla hasta ×2 o devolverla al 100 %. **Clic derecho en la M** para cambiar la salida de audio y ver las demás opciones.

## Momentos

Matiz nota cuándo estás en una llamada o en directo y te ofrece **recordar esos volúmenes aparte**.

- **En una llamada**, lo demás baja a la mitad y las voces no. Si mueves una barra, Matiz lo recuerda para la próxima.
- **En directo**, con OBS o TikTok LIVE Studio abiertos, vuelven los volúmenes que usas para transmitir.
- **Al terminar**, todo regresa a como lo tenías.

Se activan desde el aviso de la ventana o con clic derecho en la **M**. Para saberlo, Matiz solo mira qué app usa el micrófono: nunca lo escucha.

## Tú en silencio, tu público con música

<img src="docs/directo.svg" width="100%" alt="Tú: Spotify en silencio en tu Mac. Tu público: la música sigue en el directo.">

Si transmites con OBS, puedes silenciar Spotify en tu Mac y OBS lo sigue recibiendo.

<details>
<summary><strong>Cómo configurarlo en OBS</strong></summary>
<br>

1. Agrega una fuente **Captura de audio de macOS**, elige la captura de una aplicación y selecciona Spotify.
2. En Matiz, haz clic en el icono de Spotify para silenciarlo.
3. Haz una prueba antes de salir en directo. La música puede llegar más fuerte que antes; ajusta esa fuente en OBS.

Mientras OBS está abierto, Spotify pasa siempre por Matiz para que su nivel sea constante. Matiz nunca modifica el sonido de OBS ni de TikTok LIVE Studio.
</details>

## Instalar

1. **[Descarga Matiz](https://github.com/itlsz/Matiz/releases/latest)**, abre `Matiz.dmg` y arrastra la app a **Aplicaciones**.
2. Ábrela. macOS la bloqueará la primera vez porque no está notarizada por Apple.
3. Entra en **Ajustes del Sistema → Privacidad y seguridad** y pulsa **Abrir igualmente**.
4. Pulsa **Permitir** cuando pida grabar el audio del sistema. macOS exige ese permiso para cambiar el volumen de otras aplicaciones.

Necesitas macOS 14.4 o posterior, en Apple Silicon o Intel. Matiz está en español e inglés.

## Gratis, abierto y privado

**Gratis.** macOS no trae volumen por aplicación, y varias de las apps más completas que lo hacen son de pago. Matiz no cuesta nada: sin suscripciones, anuncios ni cuentas.

**Abierto.** Cualquiera puede ver cómo está hecho, usarlo, cambiarlo y compartirlo.

**Privado.** Tu audio nunca sale de tu Mac. Matiz no lo graba, no lo guarda y no se conecta a internet.

## Preguntas frecuentes

<details>
<summary><strong>No veo una aplicación en la lista</strong></summary>
<br>

Reproduce algo en ella. Aparece en cuanto usa el audio y sigue ahí hasta que la cierres. Los navegadores aparecen con solo abrirlos.
</details>

<details>
<summary><strong>¿Qué es «Sonidos de macOS»?</strong></summary>
<br>

Los sonidos del propio sistema, como los avisos o el Centro de control. Solo aparece mientras suenan.
</details>

<details>
<summary><strong>¿Puedo oír mi consola en la Mac?</strong></summary>
<br>

Sí, si la tienes conectada con una capturadora USB. Aparece en la lista como **Consola** y empieza en silencio. Pulsa su icono y permite el micrófono: macOS trata a la capturadora como uno, pero Matiz no usa el tuyo ni graba nada.

Suena por la salida elegida en la Mac. Para jugar, usa audífonos con cable, porque por Bluetooth llega con retraso.
</details>

<details>
<summary><strong>Una aplicación dejó de oírse</strong></summary>
<br>

Comprueba que no esté en silencio en Matiz. Si sigue igual, revisa el permiso de grabación de audio del sistema en **Ajustes del Sistema → Privacidad y seguridad**. Al salir de Matiz, todo vuelve a sonar normal.
</details>

<details>
<summary><strong>¿Por qué macOS dice que no puede verificarla?</strong></summary>
<br>

Porque notarizarla requiere una cuenta de desarrollador de Apple, que es de pago. Si lo prefieres, revisa el código y [compílala tú](#el-código).
</details>

<details>
<summary><strong>¿Qué no puede hacer?</strong></summary>
<br>

- Ajustar cada pestaña del navegador por separado.
- Elegir una salida de audio distinta para cada aplicación.

El sonido de las aplicaciones ajustadas sale en estéreo, y algunas pueden aparecer en la lista aunque no se oigan. Todavía no se ha probado en una Mac con Intel.
</details>

<details>
<summary><strong>¿Hay otras opciones gratuitas?</strong></summary>
<br>

Sí, como [FineTune](https://github.com/ronitsingh10/FineTune) y [Background Music](https://github.com/kyleneideck/BackgroundMusic). Matiz apuesta por lo sencillo: abrir, arrastrar y listo.
</details>

<details>
<summary><strong>¿Cómo la cierro o la desinstalo?</strong></summary>
<br>

Haz clic derecho en la **M** y elige **Salir de Matiz**. Para desinstalarla, mueve después la app a la Papelera.
</details>

## El código

Hecho con Swift, SwiftUI y Core Audio, sin bibliotecas externas. Con las herramientas de Xcode instaladas (`xcode-select --install`):

```bash
git clone https://github.com/itlsz/Matiz.git
cd Matiz
./construir.sh
```

La app queda en `construido/Matiz.app`. Con `./construir.sh dmg` creas también el instalador.

<details>
<summary><strong>Cómo funciona por dentro</strong></summary>
<br>

Matiz usa los *process taps* de Core Audio. Al ajustar una aplicación, macOS le entrega su sonido a Matiz, que lo devuelve a la salida con el volumen elegido. Las que están al 100 no se intervienen, salvo Spotify cuando OBS está abierto.

- [`Fuentes`](Fuentes): la aplicación. [`Canal.swift`](Fuentes/Canal.swift) mueve el sonido y [`Mezcla.swift`](Fuentes/Mezcla.swift) decide qué hacer con cada app.
- [`Pruebas`](Pruebas): comprueban las reglas con `./probar.sh`.
- [`Recursos`](Recursos): el icono y los textos del permiso.
- [`herramientas`](herramientas): dibujan el icono y las imágenes de esta página.

Para proteger otra aplicación o mantenerla siempre dentro de Matiz mientras usas OBS, edita las listas `intocables` y `conOBS`.
</details>

## Ayuda a mejorarlo

**No necesitas saber programar.** Si algo falla o tienes una idea, [escríbela aquí](https://github.com/itlsz/Matiz/issues). Si es un error, cuenta qué Mac tienes, tu versión de macOS y cómo repetirlo.

**Si programas**, lee [cómo contribuir](CONTRIBUTING.md), haz un *fork*, prueba tu cambio y envía un *pull request*. Lo reviso antes de incorporarlo.

¿Te sirvió? **Deja una estrella** para que más personas lo encuentren.

<br>

<p align="center">Creado por <a href="https://github.com/itlsz">iTLSZ</a> con <a href="LICENSE">licencia MIT</a>.<br>
<sub>Matiz no está afiliado a Apple, OBS, Spotify ni TikTok.</sub></p>
