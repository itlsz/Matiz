<p align="center"><img src="docs/icono.png" width="136" alt="Matiz icon: a letter M made of equalizer bars"></p>

<h1 align="center">Matiz</h1>

<p align="center"><strong>Every app at its own volume.</strong><br>
Turn each Mac app up, down or off separately, right from the menu bar.</p>

<p align="center"><a href="README.md">Español</a> | English</p>

<p align="center"><img src="docs/window.png" width="400" alt="Matiz window showing the volume of Microsoft Edge, Spotify muted, and WhatsApp"></p>

**Matiz is free and open source.** There is no paid version, account, advertising or subscription.

## Why it exists

A Mac has one volume for everything, and macOS has no built-in way to adjust each app. Some apps solve this, but several of the most complete ones are paid.

The idea came from live streaming: I wanted my audience to hear Spotify without hearing it myself, and without turning down the whole Mac. So I made Matiz, and I'm sharing it for free.

In Spanish, *matices* are the changes in intensity in music, from soft to loud. A *matiz* is also a shade of color, and here every app has its own.

## Features

- Separate volume and one-click mute for each app.
- Shows only the apps that are using audio.
- Bars that move with the sound, colored to match each app's icon.
- Remembers the volume you chose for each app.
- Can open at login.
- OBS can keep receiving an app you have muted.
- English and Spanish.
- No drivers or system extensions.

## Install

**Requires** macOS 14.4 or later, on Apple Silicon or Intel.

1. Download `Matiz.dmg` from the [latest release](https://github.com/itlsz/Matiz/releases/latest).
2. Open it and drag **Matiz** to **Applications**.
3. Open Matiz. macOS blocks it the first time because it isn't notarized by Apple.
4. Go to **System Settings → Privacy & Security**, find the message about Matiz and click **Open Anyway**.
5. When macOS asks for system audio recording access, click **Allow**. macOS requires it to change another app's sound.

To uninstall, right-click the **M** in the menu bar, choose **Quit Matiz**, and move the app to the Trash.

## Use

| To | Do this |
|---|---|
| Open or close the window | Click the **M** in the menu bar |
| Change the volume | Drag across an app's bars |
| Mute or unmute | Click the app's icon |
| Open at login | Click the power button at the top right. Green means on |
| Quit | Right-click the **M** → **Quit Matiz** |

When you quit Matiz, every app returns to its normal volume.

## Streaming with OBS

1. In OBS, add a **macOS Audio Capture** source, choose application capture and select Spotify.
2. In Matiz, click the Spotify icon to mute it.

You stop hearing it and OBS keeps receiving it. While OBS is open, Spotify always goes through Matiz so its level stays constant. The music may reach OBS louder than before, so adjust that source and test before going live. Matiz never changes the sound of OBS or TikTok LIVE Studio.

## Privacy

Audio is processed on your Mac in real time. Matiz doesn't record, store or send it, doesn't connect to the internet and collects no statistics. It only saves the volume you chose for each app.

## Build

```bash
xcode-select --install
git clone https://github.com/itlsz/Matiz.git
cd Matiz
./construir.sh        # creates construido/Matiz.app
./construir.sh dmg    # also creates the disk image
```

Matiz is written in Swift with SwiftUI and Core Audio process taps, with no external libraries. The whole app is in [`Fuentes/main.swift`](Fuentes/main.swift).

## Known limits

- Not yet tested on an Intel Mac.
- Adjusted apps play in stereo.
- Volume doesn't go above 100, and a browser shares one volume across all its tabs.
- You can't choose a different output for each app.

## Contributing

Bug reports, ideas and pull requests are welcome. Please include your macOS version, Mac model and what you tested.

## License

Created by [iTLSZ](https://github.com/iTLSZ) and released under the [MIT license](LICENSE).

Matiz is not affiliated with Apple, OBS, Spotify, TikTok, Microsoft or WhatsApp. Their names and icons belong to their owners.
