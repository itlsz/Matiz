<p align="center"><img src="docs/cover.svg" width="100%" alt="Matiz. Every app at its own volume. Free and open source for macOS"></p>

<p align="center">
<a href="https://github.com/itlsz/Matiz/releases/latest"><img src="https://img.shields.io/github/v/release/itlsz/Matiz?style=for-the-badge&label=Download&labelColor=1b1840&color=29b6e0" alt="Download the latest version"></a>
<img src="https://img.shields.io/badge/macOS-14.4%2B-5c7dff?style=for-the-badge&labelColor=1b1840" alt="macOS 14.4 or later">
<a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-d63f9c?style=for-the-badge&labelColor=1b1840" alt="MIT license"></a>
</p>

<p align="center"><a href="#what-its-for">What it's for</a> | <a href="#install">Install</a> | <a href="#use">Use</a> | <a href="#if-you-stream-live">Streaming</a> | <a href="#privacy">Privacy</a> | <a href="#questions">Questions</a> | <a href="#contributing">Contributing</a> | <a href="README.md">Español</a></p>

The music drowns out the call. The game covers your friends' voices. The browser is louder than everything else. And your Mac has **one volume for everything**.

**Matiz gives every app its own.** It lives in the menu bar, opens with a click and costs nothing: it's **free and open source**, with no paid version, accounts, ads or subscriptions.

## What it looks like

<img align="right" src="docs/window.png" width="390" alt="Matiz window: Microsoft Edge at 64, Spotify muted and WhatsApp at 100">

**Drag** across the bars to change the volume.

**Click** an app's icon to mute it.

**Watch** the bars move with the sound, each in the color of its app.

Only apps that are using audio appear, and Matiz remembers the volume you chose for each one.

<br clear="both">

## What it's for

| When… | With Matiz |
|---|---|
| **You're on a video call** | Turn the music down and keep hearing everyone |
| **You work or study** | Keep your music soft and mute the app that distracts you |
| **You play with friends** | Turn the game down and hear voice chat better |
| **You watch a video or a class** | Mute everything else without closing it |
| **One app is always too loud** | Turn it down once and Matiz remembers |
| **You stream live** | Play music for your audience without hearing it |

## Why it exists

macOS has no built-in way to set the volume of each app. Some programs solve this, but several of the most complete ones are paid, and paying for something so basic didn't feel right.

I needed to mute a single app without turning down the whole Mac. I made Matiz to solve that, and I'm sharing it so anyone, whatever they need it for, can use it **for free**, see how it works and improve it.

> In Spanish, **matices** are the changes in intensity in music, from soft to loud. A **matiz** is also a shade of color. Here every app has both.

## Install

You need **macOS 14.4 or later**, on Apple Silicon or Intel.

1. **[Download Matiz](https://github.com/itlsz/Matiz/releases/latest)**, open `Matiz.dmg` and drag the app to **Applications**.
2. **Open it.** macOS blocks it the first time because it isn't notarized by Apple.
3. Go to **System Settings → Privacy & Security**, find the message about Matiz and click **Open Anyway**.
4. Click **Allow** when it asks for system audio recording access.

Look for the **M** in the menu bar.

> [!NOTE]
> **Why does it ask to record audio?** macOS requires that permission to change another app's sound. Matiz doesn't keep any recording.

## Use

| I want to… | I do this |
|---|---|
| Open or close the window | Click the **M** in the menu bar |
| Change the volume | Drag across the bars |
| Mute or unmute | Click the app's icon |
| Open it at login | Power button, top right (green means on) |
| Quit | Right-click the **M** → **Quit Matiz** |

When you quit, every app returns to its normal volume. Matiz is in English and Spanish, following your Mac's language.

## If you stream live

<p align="center"><img src="docs/live.svg" width="100%" alt="You: Spotify muted on your Mac. Your audience: the music stays in the stream"></p>

Do you stream with OBS? Mute Spotify on your Mac and **OBS keeps receiving it**.

1. In OBS, add a **macOS Audio Capture** source, choose application capture and select Spotify.
2. In Matiz, click the Spotify icon.

> [!TIP]
> The music may reach OBS louder than before. Adjust that source in OBS and test it before going live.

While OBS is open, Spotify always goes through Matiz so its level stays constant. Matiz never changes the sound of OBS or TikTok LIVE Studio.

## Privacy

**Your audio never leaves your Mac.** Matiz processes it in real time and doesn't record, store or send it. It doesn't connect to the internet or collect statistics. It only saves your settings, on your own Mac. The whole program is in [a single file](Fuentes/main.swift).

## Questions

<details>
<summary><strong>I can't see an app in the list</strong></summary>

Play something in it. Apps appear when they use audio and stay for up to a minute after they stop.
</details>

<details>
<summary><strong>An app has gone silent</strong></summary>

Check that it isn't muted in Matiz. Then check the system audio recording permission in **System Settings → Privacy & Security**. Quitting Matiz restores normal sound.
</details>

<details>
<summary><strong>Is it the only free option?</strong></summary>

No. [FineTune](https://github.com/ronitsingh10/FineTune) and [Background Music](https://github.com/kyleneideck/BackgroundMusic) are open source too. Matiz aims to be the simplest to use: open, drag, done.
</details>

<details>
<summary><strong>How do I uninstall it?</strong></summary>

Right-click the **M**, choose **Quit Matiz** and move the app to the Trash. It installs no drivers or system extensions.
</details>

### Known limits

- Not yet tested on an Intel Mac.
- Adjusted apps play in stereo.
- Some apps keep audio open and appear even when they're silent.
- Volume doesn't go above 100, and a browser shares one volume across its tabs.
- You can't choose a different output for each app.

## Build

Swift, SwiftUI and Core Audio process taps, with no external libraries. You only need the Xcode command line tools (`xcode-select --install`):

```bash
git clone https://github.com/itlsz/Matiz.git
cd Matiz
./construir.sh        # creates construido/Matiz.app
./construir.sh dmg    # also creates the disk image
```

## Contributing

You don't need to code to help.

- **Tell me what broke or what you'd like.** Open an [issue](https://github.com/itlsz/Matiz/issues) with your macOS version, Mac model and the steps to repeat it.
- **Try Matiz on an Intel Mac** and let me know if it works.
- **Improve the code.** Fork the project, make your change and send a pull request. I review it before adding it.

Did it help? **Leave a star** so more people can find it.

## License

Created by [iTLSZ](https://github.com/itlsz) under the [MIT license](LICENSE).

<sub>Matiz is not affiliated with Apple, OBS, Spotify, TikTok, Microsoft or WhatsApp. Their names and icons belong to their owners.</sub>
