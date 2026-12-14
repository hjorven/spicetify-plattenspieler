<p align="center">
  <img src="docs/banner.svg" alt="Plattenspieler: a turntable look for Spotify, the current song's album art spins as a vinyl record" width="100%">
</p>

<p align="center">
  <a href="#install"><b>Install</b></a> ·
  <a href="https://jorven.de">jorven.de</a> ·
  <a href="#run-locally">Run locally</a>
</p>

A turntable look for Spotify: the current song's album art spins as a vinyl record. Plattenspieler is a
[Spicetify](https://spicetify.app) custom app for the Spotify desktop client, written in TypeScript.

![Plattenspieler with the Modern finish](docs/screenshots/modern.png)

## Features

- The record spins at 33⅓, 45 or 78 RPM. On Auto, songs under 2 minutes play at 78, under 4 minutes at 45, the rest
  at 33⅓. The speed can also be fixed in the header.
- Like a real platter, the record takes 0.9 s to spin up and 1.6 s to slow down. This inertia can be turned off.
- The tonearm moves from the outer to the inner groove over the length of the song and lifts slightly while paused.
- A peak meter with two bars (L/R) follows the loudness of the song, rebuilt from Spotify's audio analysis and mapped
  from -40 dB to 0 dB. The analysis is mono, so in `track` mode both bars show the same value. A small label shows where the signal comes from: `track` (audio analysis), `live` (Spotify's
  real-time analyser, when a client exposes one) or `simulated` (podcasts, local files, or while the analysis loads).
- Three finishes. *Modern* is a dark deck with green LEDs. *Silver* restyles the whole page as early-80s hi-fi gear
  with brushed aluminium and VFD displays. *Spotify* takes its colours from your Spicetify theme.
- Keyboard: Space or Enter on the record plays and pauses, the arrow keys on the progress bar seek by 5 s, Home and
  End jump to the start and end, Esc closes the settings.
- With `prefers-reduced-motion` the record does not rotate and the tonearm jumps straight to its position.

<table>
  <tr>
    <td><img src="docs/screenshots/silver.png" alt="Plattenspieler with the Silver finish" /></td>
    <td><img src="docs/screenshots/spotify.png" alt="Plattenspieler with the Spotify finish" /></td>
    <td><img src="docs/screenshots/settings.png" alt="The settings window" /></td>
  </tr>
  <tr>
    <td align="center">Silver finish</td>
    <td align="center">Spotify finish</td>
    <td align="center">Settings window</td>
  </tr>
</table>

## The hard part

Spotify only reports the playback position every few hundred milliseconds, so a tonearm that follows those reports
moves in small jumps. The app stores the last report as an anchor and extrapolates from it on every frame
(`estimateProgress` in [`src/lib/motion.ts`](src/lib/motion.ts)). A critically damped spring with stiffness 45 then
pulls the arm towards that target, so it glides after a seek or a song change and never overshoots. One
`requestAnimationFrame` loop in [`src/hooks/useTurntableMotion.ts`](src/hooks/useTurntableMotion.ts) moves the
platter, the arm and the progress bar by writing straight to the DOM through refs, so React does not re-render 60 times
a second. The loop stops once the record stands still and both springs have settled.

## Tech stack

- TypeScript and JSX, using Spotify's own React through `Spicetify.React` (React is not bundled)
- esbuild for the build, vitest for 47 unit tests, GitHub Actions for CI
- No backend: settings are stored in `localStorage` in the Spotify client under `plattenspieler:settings`
- Distributed as three files in `dist/` that the installers download from this repository

## Install

You need the Spotify desktop app and [Spicetify](https://spicetify.app/docs/getting-started), applied at least once.
The installers need neither Git nor Node.js.

Linux and macOS:

```bash
curl -fsSL https://raw.githubusercontent.com/hjorven/spicetify-plattenspieler/master/install.sh | bash
```

Windows (PowerShell):

```powershell
iwr -useb https://raw.githubusercontent.com/hjorven/spicetify-plattenspieler/master/install.ps1 | iex
```

The installer finds your Spicetify `CustomApps` folder, downloads `index.js`, `style.css` and `manifest.json` from
`dist/`, registers the app and runs `spicetify apply`. Spotify restarts and **Plattenspieler** appears in the sidebar.
If `spicetify apply` reports an outdated backup, which is common after a Spotify update, the installer runs
`spicetify backup apply` and, if that fails too, `spicetify restore backup apply`.

It installs the newest GitHub release, or `master` when there is none. Options are set as
environment variables:

| Variable | Effect |
|----------|--------|
| `PLATTENSPIELER_REF` | Install a specific tag or branch, for example `master` |
| `PLATTENSPIELER_NO_APPLY=1` | Copy and register only, do not run `spicetify apply` |
| `SPICETIFY_CONFIG` | Your Spicetify config folder, if it is not the default |

To update, run the install command again.

To uninstall on Linux and macOS:

```bash
curl -fsSL https://raw.githubusercontent.com/hjorven/spicetify-plattenspieler/master/install.sh | bash -s -- --uninstall
```

To uninstall on Windows:

```powershell
$env:PLATTENSPIELER_UNINSTALL = "1"; iwr -useb https://raw.githubusercontent.com/hjorven/spicetify-plattenspieler/master/install.ps1 | iex
```

Open a new PowerShell window before you install again.

<details>
<summary>Manual installation</summary>

Copy the three files from [`dist/`](dist) into a folder named `plattenspieler` inside the `CustomApps` folder next to
your Spicetify config (`spicetify path -c` prints the config file). Then run:

```bash
spicetify config custom_apps plattenspieler
spicetify apply
```

</details>

### Troubleshooting

| Problem | What to do |
|---------|-----------|
| The app does not show up in the sidebar | Run `spicetify config custom_apps` and check that `plattenspieler` is listed, then run `spicetify apply` again. |
| "Plattenspieler crashed" page | Click **Try again**. If it happens again, open an [issue](https://github.com/hjorven/spicetify-plattenspieler/issues/new/choose) and paste the error shown on the page. |
| The peak meter label says `simulated` | Spotify has no audio analysis for this item (podcasts, local files), the analysis is still loading, or your Spicetify version has no `getAudioData`. The meter then shows a beat-like signal. |
| The installer says "Spicetify CLI not found" | Install Spicetify first and open a new terminal. |
| Spotify (Flatpak) crashes with `GPU process isn't usable` | Not caused by this app. Start Spotify with `--disable-gpu`. |
| The app is gone after a Spotify update | Spotify updates remove Spicetify. Run `spicetify backup apply`. |

### Privacy

The app makes no requests to anyone but Spotify. Cover images come from Spotify's image server (`i.scdn.co`) and the
peak meter asks Spotify for the song's audio analysis through Spicetify, using your Spotify session. There is no
analytics and no account. The installers only contact GitHub. Details in [SECURITY.md](SECURITY.md).

## Run locally

Requirements: Node.js 20 or newer. The browser preview needs no Spotify.

```bash
git clone https://github.com/hjorven/spicetify-plattenspieler.git
cd spicetify-plattenspieler
npm ci
npm run check
npm run preview
```

`npm run check` runs the type check, the unit tests and the build. `npm run preview` builds the app. Then open
`dev/preview.html` in Chrome, Chromium or Firefox: it runs the app with a fake Spotify player and three test tracks.

To try your build in the real Spotify client (Linux and macOS, with Spicetify installed):

```bash
./update.sh
```

It builds, backs up the installed copy, copies `dist/` into Spicetify and runs `spicetify apply`. See
[DEVELOPMENT.md](DEVELOPMENT.md) for the folder it uses and for debugging inside Spotify.

## Project structure

```text
spicetify-plattenspieler/
├── src/lib/            pure logic: motion, geometry, loudness, settings (unit-tested)
├── src/hooks/          connect Spicetify player events and the DOM to React
├── src/components/     turntable, tonearm, track card, peak meter, settings window
├── src/style.css       all styles, including the three finishes
├── test/               vitest unit tests for src/lib
├── dev/preview.html    browser preview with a fake Spotify player
├── dist/               built app that Spicetify loads (committed)
├── install.sh          one-line installer for Linux and macOS
├── install.ps1         one-line installer for Windows
├── update.sh           installs your local build into Spicetify
├── ARCHITECTURE.md     how the app works inside
├── DEVELOPMENT.md      setup, commands, debugging, releasing
├── CONTRIBUTING.md     how to report bugs and open a pull request
└── TESTING.md          manual test checklist for Spotify
```

## Credits

The page layout, the settings window and the one-line installers follow patterns from
[listening-stats](https://github.com/HeadshotInteractive/listening-stats) (MIT). No code was copied verbatim.

## License

Released under the [MIT License](LICENSE). Release history in [CHANGELOG.md](CHANGELOG.md).

---

<p align="center"><sub>Made in Berlin by <a href="https://jorven.de">Jorven</a></sub></p>
