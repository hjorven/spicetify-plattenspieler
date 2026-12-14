# Changelog

All notable changes to this project are documented here.
Format based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
No version has been tagged yet. The dates are the dates of the commits on `master`.

## [Unreleased]

### Added
- Silver finish is back as a full hi-fi skin modeled on real early-80s silver components: brushed aluminum, VFD displays, segmented peak power meter with scale, bevelled keys with indicator LEDs, amber badge, chrome feet (2026-11-06)
- One-line installers like listening-stats: `install.sh` (Linux/macOS) and `install.ps1` (Windows) download the built files from `dist/` (at the newest release tag, otherwise `master`), find the Spicetify `CustomApps` folder, register the app and run `spicetify apply`, with `backup apply` and `restore backup apply` as fallbacks; both can uninstall (2026-11-06)
- Release workflow: pushing a `v*` tag builds the app and publishes a GitHub release with `plattenspieler.zip` and the three files, if the tag matches `package.json` (2026-11-06)
- Peak meter shows the real loudness of the playing song from Spotify's audio analysis (`Spicetify.getAudioData`), synced to the extrapolated position; pill shows `live`, `track` or `simulated` (2026-11-06)
- `dev/preview.html` fakes `getAudioData` so the meter can be checked in the browser (2026-11-06)

### Changed
- Theme `2000s` is renamed to `silver`; saved settings are migrated automatically
- Peak meter bars use `clip-path` instead of `scaleX`
- `update.sh` and `.gitignore` comments and messages are now in English

### Documentation
- README rewritten in the jorven.de layout: banner, features with the numbers from the code, the hard part, install, run locally, project structure
- Fact fixes across ARCHITECTURE.md, DEVELOPMENT.md, CONTRIBUTING.md, TESTING.md and SECURITY.md (keyboard keys, responsive breakpoints, installer behavior, missing `inertia` setting)
- Security reports go to an email address, because private vulnerability reporting is not enabled on the repository
- Earlier (2026-11-06): CONTRIBUTING.md, DEVELOPMENT.md, SECURITY.md, CODE_OF_CONDUCT.md, issue templates (bug, idea, question), a pull request template and the browser preview `dev/preview.html` (`npm run preview`)

## [1.0.0] – 2026-11-06 – Complete rewrite

Version number of `package.json`; never tagged.

### Animation
- New animation engine: one `requestAnimationFrame` loop writes transforms via refs, no React re-render per frame
- Platter integrates its own angle with spin-up/spin-down inertia (toggle in settings); pause, resume and RPM changes no longer make it jump
- Tonearm follows an extrapolated position with a critically damped spring, lifts slightly while paused
- Progress bar and time labels move continuously between Spotify's position updates
- Loop stops once everything has settled; `prefers-reduced-motion` disables rotation and springs

### UI
- New layout in the style of listening-stats: sticky header with status pill, speed segment control and settings button; cards with eyebrow + title; stat tiles (speed, length, revolutions, finish)
- Now-playing card with cover, album, progress bar and previous / play-pause / next
- VU meter as a horizontal level card with peak markers and live/simulated indicator (`track` was added later)
- Speed indicator LEDs and status LED on the plinth; page chrome follows the Spicetify color scheme

### Changed
- Source rewritten in TypeScript + JSX under `src/`, split into components, hooks and pure logic modules
- Build with esbuild into `dist/` (React is taken from `Spicetify.React`, not bundled); `dist/` is committed so installing needs no Node.js
- `update.sh` runs `npm run check` and installs from `dist/`

### Added
- Unit tests (vitest) for formatting, settings migration, geometry/RPM, player reading and VU math
- Focus trap in the settings window
- CI: typecheck, tests, build and a check that `dist/` is up to date
- Settings window (gear icon) with Display / Turntable / About tabs, closable via Esc, X or background click
- Third theme "Spotify" that follows the active Spicetify color scheme
- Settings for fixed RPM (33⅓ / 45 / 78 or auto), VU meter on/off, track info on/off, click-to-play on/off
- Click (or Space/Enter) on the record toggles play/pause
- Keyboard seeking on the progress bar (arrow keys ±5 s, Home/End) with slider ARIA attributes
- Fallback vinyl label when a track has no (loadable) album art
- Error boundary with retry instead of Spotify's generic error page
- `prefers-reduced-motion` support and visible keyboard focus
- `shellcheck` for `update.sh` in CI

### Changed
- Player data is read via `Spicetify.Player.getDuration/getProgress/isPlaying` with fallback to `Player.data`
- `spotify:image:` cover URIs are converted to `https://i.scdn.co/image/` URLs
- VU meter is its own component, so the turntable no longer re-renders 20 times per second
- Settings stored as one JSON object (`plattenspieler:settings`), old theme key is migrated
- Seek uses milliseconds instead of a ratio
- `update.sh` uses its own directory as source by default
- Repository links point to `hjorven/spicetify-plattenspieler`

### Fixed
- Paused track was shown as playing after any `onprogress` event
- Event listeners were not removed on unmount in every Spicetify version (now `removeEventListener`)
- Global SVG gradient ids could collide with other apps (now prefixed)
- Module-level `savedProgress` shared state between mounts

## Unversioned – 2026-07-02

First commits on GitHub.

### Added
- Stereo VU meter box on right side with peak hold and beat-responsive animation
- Vinyl rotation speed adapts to song length (78 RPM for <2 min, 45 RPM for 2-4 min, 33⅓ RPM for >4 min)
- Two themes: Modern (dark, rounded, green) and 2000s (silver, square, blue)
- Theme selector buttons in the UI
- Footer with "Made by Jorven" and GitHub link
- English UI (translated from German)

### Changed
- VU meter pauses when playback is paused (freezes at current position)
- Analyser search retries periodically if not immediately available
- Fallback VU data uses beat-simulated pattern when no real analyser found
- Progress bar now reads from persisted progress (no reset on pause)
- Inline animation control via `animationPlayState` for vinyl freeze on pause
- Cleaned up code structure (separated `readPlayer`, consolidated state)

### Fixed
- Progress bar resetting to 0 on pause (now uses `savedProgress` module variable)
- Tonearm jumping to outer position on pause (angle depends only on `hasTrack + progress`)
- Vinyl restarting rotation from 0° on resume (uses `animationPlayState: paused`)
- Play button lag (immediate `hasTrack: true` in `onplaypause`)
- "No track playing" shown during playback (`data.item` vs `data.track` fallback)
- GPU crash risk (`will-change: transform` removed)

## [0.1.0] – Initial functional version (described in the first commit, no own commit)

### Added
- `RecordPlayer` component with spinning vinyl, SVG tonearm, progress bar
- German UI with idle state ("Kein Song wird wiedergegeben")
- Responsive geometry via `ResizeObserver`
- Play/pause status dot (green/orange)
- Clickable progress bar with seek support
- Spicetify integration (`manifest.json`, route `/plattenspieler`)
- Deployment script `update.sh` with backup and syntax check

### Fixed
- Tonearm invisible → removed `overflow: hidden` on turntable
- Tonearm wrong angle → corrected `baseAngle` offset
- Title clipping into record → info section moved outside turntable
- Syntax errors → bracket nesting fixed, template literals → string concat
- Rest position wrong → `REST_ANGLE` changed from -8° to 80°
- GPU crash risk → `will-change: transform` removed

### Known (not app-related)
- Spotify Flatpak GPU crash on song start (`gpu_data_manager_impl_private.cc:417`)
