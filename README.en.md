<p align="center"><img src="docs/cover.svg" width="100%" alt="Matiz. Every app at its own volume. Free and open source for macOS"></p>

<p align="center">
<a href="https://github.com/itlsz/Matiz/releases/latest"><img src="https://img.shields.io/github/v/release/itlsz/Matiz?style=for-the-badge&label=Download&labelColor=1b1840&color=29b6e0" alt="Download the latest version"></a>
<img src="https://img.shields.io/badge/macOS-14.4%2B-5c7dff?style=for-the-badge&labelColor=1b1840" alt="macOS 14.4 or later">
<a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-d63f9c?style=for-the-badge&labelColor=1b1840" alt="MIT license"></a>
</p>

<p align="center"><a href="README.md">Español</a> | English</p>

Your Mac has one volume for everything. **Matiz gives each app its own**, right from the menu bar.

## A volume for every moment

<img src="docs/uses.svg" width="100%" alt="On a video call, turn down the music and not the voices. Playing with friends, hear your team and not just the game. Studying or working, soft music and no distractions. Watching a movie, everything else goes quiet.">

## This easy

<img src="docs/window.svg" width="100%" alt="The Matiz window. The power button makes it open with your Mac. Drag across the bars to change the volume. Click an app's icon to mute or unmute it.">

Click the **M** in the menu bar to open or close the window. You see the open apps that can play sound, and Matiz remembers the volume of each one.

**Right-click an app** to boost it up to ×2 or reset it to 100%. **Right-click the M** to change the audio output and see the other options.

## Moments

Matiz notices when you are on a call or live and offers to **remember those volumes separately**.

- **On a call**, everything else drops to half and the voices don't. Move a bar and Matiz remembers it for next time.
- **Live**, with OBS or TikTok LIVE Studio open, the volumes you stream with come back.
- **When you finish**, everything returns to how you had it.

Turn them on from the notice in the window or by right-clicking the **M**. To know, Matiz only checks which app is using the microphone: it never listens to it.

## Silence for you, music for your audience

<img src="docs/live.svg" width="100%" alt="You: Spotify muted on your Mac. Your audience: the music stays in the stream.">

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

1. **[Download Matiz](https://github.com/itlsz/Matiz/releases/latest)**, open `Matiz.dmg` and drag the app to **Applications**.
2. Open it. macOS blocks it the first time because it isn't notarized by Apple.
3. Go to **System Settings → Privacy & Security** and click **Open Anyway**.
4. Click **Allow** when it asks to record system audio. macOS requires that permission to change the volume of other apps.

You need macOS 14.4 or later, on Apple Silicon or Intel. Matiz is in English and Spanish.

## Free, open and private

**Free.** macOS has no per-app volume, and several of the most complete apps that add it are paid. Matiz costs nothing: no subscriptions, ads or accounts.

**Open.** Anyone can see how it's made, use it, change it and share it.

**Private.** Your audio never leaves your Mac. Matiz doesn't record it, store it or connect to the internet.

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
- Choose a different audio output for each app.

Adjusted apps play in stereo, and some may appear in the list even when silent. It hasn't been tested on an Intel Mac yet.
</details>

<details>
<summary><strong>Are there other free options?</strong></summary>
<br>

Yes, such as [FineTune](https://github.com/ronitsingh10/FineTune) and [Background Music](https://github.com/kyleneideck/BackgroundMusic). Matiz keeps things simple: open, drag, done.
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

The app is created at `construido/Matiz.app`. Run `./construir.sh dmg` to create the installer too. The app is in [`Fuentes`](Fuentes), and `./probar.sh` checks its rules.

## Help improve it

**You don't need to code.** If something fails or you have an idea, [write it here](https://github.com/itlsz/Matiz/issues). For a bug, include your Mac model, macOS version and how to repeat it.

**If you code**, fork the project, test your change and send a pull request. I review it before adding it.

Did it help? **Leave a star** so more people can find it.

<br>

<p align="center">Created by <a href="https://github.com/itlsz">iTLSZ</a> under the <a href="LICENSE">MIT license</a>.<br>
<sub>Matiz is not affiliated with Apple, OBS, Spotify or TikTok.</sub></p>
