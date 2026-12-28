<p align="center"><a href="https://github.com/itlsz/Matiz/releases/latest"><picture><source media="(max-width: 600px)" srcset="docs/es/portada-celular.gif"><img src="docs/es/portada.gif" width="100%" alt="Matiz. Baja la música. No la llamada. Un volumen para cada app, desde la barra de menú. En la ventana, Spotify baja de 100 a 28 y FaceTime sigue en 100."></picture></a></p>

<p align="center"><a href="https://github.com/itlsz/Matiz/releases/latest/download/Matiz.dmg"><img src="docs/es/descargar.svg" height="60" alt="Descargar para Mac"></a></p>

<p align="center">Gratis y de código abierto. Para macOS 14.4 o posterior.<br>Español | <a href="README.en.md">English</a></p>

Tu Mac tiene un solo volumen para todo. Si bajas la música, también bajas la llamada. **Matiz le da un volumen a cada aplicación**, desde la barra de menú.

## Úsala en tres pasos

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/es/pasos-celular.svg"><img src="docs/es/pasos.svg" width="100%" alt="1. Haz clic en la M de la barra de menú y aparecen tus apps abiertas. 2. Mueve la barra de una app; Matiz recuerda su volumen. 3. Haz clic en su icono para silenciarla; otro clic y vuelve."></picture></p>

## Un ecualizador que se entiende

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/es/ecualizador-celular.png"><img src="docs/es/ecualizador.png" width="100%" alt="El ecualizador abierto en la ventana de Matiz: cinco barras de colores llamadas Graves, Cuerpo, Voces, Claridad y Brillo, con el sonido Música elegido."></picture></p>

Funciona para toda la Mac y **cada salida recuerda el suyo**: tus audífonos y tus parlantes pueden sonar distinto. Viene apagado, y las apps de llamadas quedan fuera para no estropear la voz.

## Un volumen para cada momento

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/es/usos-celular.svg"><img src="docs/es/usos.svg" width="100%" alt="En una videollamada, bajas la música y no las voces. Jugando con amigos, oyes a tu equipo y no solo el juego. Estudiando o trabajando, música suave y sin distracciones. Viendo una película, lo demás se calla sin cerrarlo."></picture></p>

También puedes:

- **Mandar cada app a una salida distinta**, con el icono junto a su nombre: música en los parlantes y la llamada en los audífonos. Aparece cuando hay más de una salida conectada.
- **Reforzar una app que suena bajito** hasta ×2, con clic derecho en ella.
- **Cambiar la salida de audio**, con clic derecho en la **M**.
- **Oír tu consola en la Mac**, si la tienes conectada con una capturadora USB.

## Tú en silencio, tu público con música

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/es/directo-celular.svg"><img src="docs/es/directo.svg" width="100%" alt="Tú: Spotify en silencio en tu Mac. Tu público: la música sigue en el directo."></picture></p>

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

1. **[Descarga Matiz](https://github.com/itlsz/Matiz/releases/latest/download/Matiz.dmg)**, abre `Matiz.dmg` y arrastra la app a **Aplicaciones**.
2. Ábrela. La primera vez verás el aviso que explicamos aquí abajo.
3. Pulsa **Permitir** cuando pida grabar el audio del sistema. macOS exige ese permiso para cambiar el volumen de otras apps. Matiz no graba nada.

> [!IMPORTANT]
> **La primera vez, macOS dirá que no puede comprobar si Matiz tiene software malicioso.** Sale porque la app no está notarizada por Apple, no porque haya encontrado un virus. Para abrirla:
>
> 1. Pulsa **Listo**. No la muevas a la papelera.
> 2. Abre **Ajustes del Sistema → Privacidad y seguridad** y baja hasta **Seguridad**.
> 3. Junto a Matiz, pulsa **Abrir igualmente** y escribe la contraseña de tu Mac.
>
> Solo se hace una vez por versión. Si no ves el botón, intenta abrir Matiz otra vez y vuelve a mirar.

Funciona en Apple Silicon e Intel, aunque en Intel todavía no se ha probado. Está en español e inglés.

## Tu audio se queda en tu Mac

Matiz **no graba, no guarda y no envía** lo que oyes. Solo se conecta a internet si tú lo aceptas, y únicamente para mirar en GitHub, una vez al día, si hay una versión nueva. No tiene cuentas, anuncios ni suscripciones. El código está aquí para que cualquiera pueda comprobarlo.

## ¿Matiz u otra app?

Matiz apuesta por lo sencillo: abrir, arrastrar y listo. Si necesitas efectos, un ecualizador más detallado o correcciones para tu modelo de audífonos, FineTune o SoundSource te servirán más.

<details>
<summary><strong>Comparar con FineTune, Background Music y SoundSource</strong></summary>
<br>

| | Matiz | [FineTune](https://github.com/ronitsingh10/FineTune) | [Background Music](https://github.com/kyleneideck/BackgroundMusic) | [SoundSource](https://rogueamoeba.com/soundsource/) |
| --- | :---: | :---: | :---: | :---: |
| Precio | Gratis | Gratis | Gratis | 49 USD, con prueba gratis |
| macOS | 14.4 o posterior | 15 o posterior | 10.13 o posterior | 15 o posterior |
| Volumen por app | Sí | Sí | Sí | Sí |
| Refuerzo | Hasta ×2 | Hasta ×4 | Sí | Sí |
| Ecualizador | 5 barras | 10 bandas | – | 10 bandas |
| Salida distinta para cada app | Sí | Sí | – | Sí |
| Oír una consola con capturadora USB | Sí | – | – | – |
| Código abierto | MIT | GPL v3 | GPL v2 | No |

<sub>Datos de sus páginas oficiales, consultadas el 27 de diciembre de 2026. «–» significa que no lo mencionan.</sub>
</details>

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
- Enviar una aplicación a dos salidas a la vez.

El sonido de las aplicaciones ajustadas sale en estéreo, y algunas pueden aparecer en la lista aunque no se oigan. Todavía no se ha probado en una Mac con Intel.
</details>

<details>
<summary><strong>¿Cómo la actualizo?</strong></summary>
<br>

Desde la versión 1.5, Matiz te avisa en su ventana si lo aceptas. Puedes cambiarlo con clic derecho en la **M** → **Avisar de versiones nuevas**. Las anteriores no avisan.

1. Haz clic derecho en la **M** y elige **Salir de Matiz**.
2. [Descarga la última versión](https://github.com/itlsz/Matiz/releases/latest/download/Matiz.dmg), arrástrala a **Aplicaciones** y elige **Reemplazar**. Tus volúmenes se conservan.
3. Ábrela como la primera vez. macOS puede volver a pedirte los permisos.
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

Matiz usa los *process taps* de Core Audio. Al ajustar una aplicación, macOS le entrega su sonido a Matiz, que lo devuelve a la salida con el volumen elegido. Las que están al 100 no se intervienen, salvo con el ecualizador encendido, si tienen su propia salida o Spotify cuando OBS está abierto.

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
