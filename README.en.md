<p align="center"><a href="https://github.com/itlsz/Matiz/releases/latest"><picture><source media="(max-width: 600px)" srcset="docs/en/portada-celular.gif"><img src="docs/en/portada.gif" width="100%" alt="Matiz. Less music. Same call. A volume for every app, right in your menu bar. In the window, Spotify goes from 100 to 28 and FaceTime stays at 100."></picture></a></p>

<p align="center"><a href="https://github.com/itlsz/Matiz/releases/latest/download/Matiz.dmg"><img src="docs/en/descargar.svg" height="60" alt="Download for Mac"></a></p>

<p align="center">Free and open source. For macOS 14.4 or later.<br><a href="README.md">Español</a> | English</p>

Your Mac has a single volume for everything. Turn down the music and the call goes down too. **Matiz gives each app its own volume**, right from the menu bar.

## Use it in three steps

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/en/pasos-celular.svg"><img src="docs/en/pasos.svg" width="100%" alt="1. Click the M in the menu bar and your open apps show up. 2. Drag an app’s bar; Matiz remembers its volume. 3. Click its icon to mute it; click again to unmute."></picture></p>

## An equalizer that makes sense

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/en/ecualizador-celular.png"><img src="docs/en/ecualizador.png" width="100%" alt="The equalizer open in the Matiz window: five colored bars named Bass, Body, Vocals, Clarity and Treble, with the Music sound selected."></picture></p>

It works for the whole Mac and **each output remembers its own**: your headphones and speakers can sound different. It’s off by default, and calling apps are left out so voices stay clear.

## A volume for every moment

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/en/usos-celular.svg"><img src="docs/en/usos.svg" width="100%" alt="On a video call, turn down the music and not the voices. Playing with friends, hear your team and not just the game. Studying or working, soft music and no distractions. Watching a movie, everything else goes quiet."></picture></p>

You can also:

- **Send each app to a different output** with the icon next to its name: music on the speakers and the call on your headphones. It shows up when more than one output is connected.
- **Boost a quiet app** up to ×2 by right-clicking it.
- **Change the audio output** by right-clicking the **M**.
- **Hear your console on your Mac** if it’s connected through a USB capture card.

## Silence for you, music for your audience

<p align="center"><picture><source media="(max-width: 600px)" srcset="docs/en/directo-celular.svg"><img src="docs/en/directo.svg" width="100%" alt="You: Spotify muted on your Mac. Your audience: the music stays in the stream."></picture></p>

If you stream with OBS, you can mute Spotify on your Mac and OBS keeps receiving it.

<details>
<summary><strong>How to set it up in OBS</strong></summary>
<br>

1. Add a **macOS Audio Capture** source, choose application capture and select Spotify.
2. In Matiz, click the Spotify icon to mute it.
3. Test it before going live. The music may arrive louder than before; adjust that source in OBS.

While OBS is open, Spotify always goes through Matiz so its level stays constant. Matiz never changes the sound of OBS or TikTok LIVE Studio.
</details>

## Install

1. **[Download Matiz](https://github.com/itlsz/Matiz/releases/latest/download/Matiz.dmg)**, open `Matiz.dmg` and drag the app to **Applications**.
2. Open it. The first time you’ll see the warning explained below.
3. Click **Allow** when it asks to record system audio. macOS requires that permission to change the volume of other apps. Matiz doesn’t record anything.

> [!IMPORTANT]
> **The first time, macOS will say it can’t check Matiz for malicious software.** That’s because Apple hasn’t notarized the app, not because it found a virus. To open it:
>
> 1. Click **Done**. Don’t move it to the Trash.
> 2. Open **System Settings → Privacy & Security** and scroll down to **Security**.
> 3. Next to Matiz, click **Open Anyway** and enter your Mac’s password.
>
> You only do this once per version. If you don’t see the button, try to open Matiz again and look once more.

It runs on Apple Silicon and Intel, although Intel hasn’t been tested yet. It’s in English and Spanish.

## Your audio stays on your Mac

Matiz **doesn’t record, store or send** what you hear. It only connects to the internet if you say yes, and just to check GitHub, once a day, for a new version. There are no accounts, ads or subscriptions. The code is here so anyone can check.

## Matiz or another app?

Matiz keeps it simple: open, drag, done. If you need effects, a more detailed equalizer or corrections for your headphone model, FineTune or SoundSource will suit you better.

<details>
<summary><strong>Compare with FineTune, Background Music and SoundSource</strong></summary>
<br>

| | Matiz | [FineTune](https://github.com/ronitsingh10/FineTune) | [Background Music](https://github.com/kyleneideck/BackgroundMusic) | [SoundSource](https://rogueamoeba.com/soundsource/) |
| --- | :---: | :---: | :---: | :---: |
| Price | Free | Free | Free | 49 USD, with a free trial |
| macOS | 14.4 or later | 15 or later | 10.13 or later | 15 or later |
| Volume per app | Yes | Yes | Yes | Yes |
| Boost | Up to ×2 | Up to ×4 | Yes | Yes |
| Equalizer | 5 bars | 10 bands | – | 10 bands |
| Different output for each app | Yes | Yes | – | Yes |
| Hear a console through a USB capture card | Yes | – | – | – |
| Open source | MIT | GPL v3 | GPL v2 | No |

<sub>Taken from their official pages on December 27, 2026. “–” means they don’t mention it.</sub>
</details>

## Questions

<details>
<summary><strong>I can't see an app in the list</strong></summary>
<br>

Play something in it. Apps appear as soon as they use audio and stay until you quit them. Browsers appear as soon as they are open.
</details>

<details>
<summary><strong>What is “macOS sounds”?</strong></summary>
<br>

Sounds from the system itself, such as alerts or Control Center. It only appears while they play.
</details>

<details>
<summary><strong>Can I hear my console on the Mac?</strong></summary>
<br>

Yes, if it’s connected through a USB capture card. It appears in the list as **Console** and starts muted. Click its icon and allow microphone access: macOS treats the capture card as one, but Matiz doesn’t use your own microphone or record anything.

It plays through the output selected on your Mac. Use wired headphones for gaming, because Bluetooth adds delay.
</details>

<details>
<summary><strong>An app has gone silent</strong></summary>
<br>

Check that it isn't muted in Matiz. Then check the system audio recording permission in **System Settings → Privacy & Security**. Quitting Matiz returns everything to normal.
</details>

<details>
<summary><strong>Why does macOS say it can't verify it?</strong></summary>
<br>

Notarizing it requires a paid Apple developer account. If you prefer, review the code and [build it yourself](#the-code).
</details>

<details>
<summary><strong>What can't it do?</strong></summary>
<br>

- Adjust each browser tab separately.
- Send one app to two outputs at once.

Adjusted apps play in stereo, and some may appear in the list even when silent. It hasn't been tested on an Intel Mac yet.
</details>

<details>
<summary><strong>How do I update it?</strong></summary>
<br>

Since version 1.5, Matiz tells you in its window if you say yes. You can change this by right-clicking the **M** → **Tell me about new versions**. Earlier versions don’t tell you.

1. Right-click the **M** and choose **Quit Matiz**.
2. [Download the latest version](https://github.com/itlsz/Matiz/releases/latest/download/Matiz.dmg), drag it to **Applications** and choose **Replace**. Your volumes are kept.
3. Open it the way you did the first time. macOS may ask for permissions again.
</details>

<details>
<summary><strong>How do I quit or uninstall it?</strong></summary>
<br>

Right-click the **M** and choose **Quit Matiz**. To uninstall it, then move the app to the Trash.
</details>

## The code

Made with Swift, SwiftUI and Core Audio, with no external libraries. With the Xcode tools installed (`xcode-select --install`):

```bash
git clone https://github.com/itlsz/Matiz.git
cd Matiz
./construir.sh
```

The app is created at `construido/Matiz.app`. Run `./construir.sh dmg` to create the installer too.

<details>
<summary><strong>How it works inside</strong></summary>
<br>

Matiz uses Core Audio *process taps*. When you adjust an app, macOS hands its sound to Matiz, which plays it back at the volume you chose. Apps at 100 are left alone, unless the equalizer is on, they have their own output, or it’s Spotify while OBS is open.

- [`Fuentes`](Fuentes): the app. [`Canal.swift`](Fuentes/Canal.swift) moves the sound and [`Mezcla.swift`](Fuentes/Mezcla.swift) decides what to do with each app.
- [`Pruebas`](Pruebas): check the rules with `./probar.sh`.
- [`Recursos`](Recursos): the icon and the permission texts.
- [`herramientas`](herramientas): draw the icon and the images on this page.

To protect another app, or to keep it always inside Matiz while you use OBS, edit the `intocables` and `conOBS` lists.
</details>

## Help improve it

**You don't need to code.** If something fails or you have an idea, [write it here](https://github.com/itlsz/Matiz/issues). For a bug, include your Mac model, macOS version and how to repeat it.

**If you code**, read [how to contribute](CONTRIBUTING.md) (in Spanish), fork the project, test your change and send a pull request. I review it before adding it.

Did it help? **Leave a star** so more people can find it.

<br>

<p align="center">Created by <a href="https://github.com/itlsz">iTLSZ</a> under the <a href="LICENSE">MIT license</a>.<br>
<sub>Matiz is not affiliated with Apple, OBS, Spotify or TikTok.</sub></p>
