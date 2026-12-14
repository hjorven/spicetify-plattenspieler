# Test Checklist – Plattenspieler

Manual checklist to run through after every update.

## 0. Automated checks

```bash
npm run check
```

- [ ] Typecheck, unit tests and build pass → proceed
- [ ] Errors → fix first

## 1. App loads

- [ ] Spotify starts, sidebar shows "Plattenspieler" icon (inactive/active SVG distinct)
- [ ] Click icon → page `/plattenspieler` opens without blank/error screen

## 2. Idle state (no track)

- [ ] Without a playing song: vinyl icon + "No track playing" text visible
- [ ] Tonearm in rest position (REST_ANGLE, points down-right, ~80°)
- [ ] Status dot is off (not green)

## 3. Song start

- [ ] Album art appears correctly on the platter
- [ ] Vinyl rotates (speed depends on song length)
- [ ] Tonearm moves smoothly to starting position
- [ ] Status dot turns green
- [ ] Title, artist and album shown in the Now playing card (next to the turntable, below it under 960 px)
- [ ] Peak meter card visible, bars move with music (pill shows live, track or simulated)

## 4. Playback progress

- [ ] Progress bar fills matching actual song position
- [ ] Time labels (`m:ss`) show the elapsed time on the left and the remaining time (`-m:ss`) on the right
- [ ] Tonearm moves continuously from outer to inner groove
- [ ] At song end: tonearm near inner position (maxAngle)

## 5. Pause and play

- [ ] Pause → the record slows down and stops where it is (no reset to 0°)
- [ ] Status dot turns orange
- [ ] Tonearm stays at its position (no jump) and lifts slightly
- [ ] Peak meter bars and peak markers fall to 0
- [ ] Play → rotation continues smoothly
- [ ] Peak meter bars move again

## 6. Song change

- [ ] Next song → album art, track name, artist name update immediately
- [ ] Tonearm returns to outer position for new song
- [ ] Progress bar resets to 0
- [ ] Vinyl speed adjusts if song length changed significantly

## 7. Progress bar click (seek)

- [ ] Click on progress bar → song jumps to that position
- [ ] Tonearm angle updates to match new position
- [ ] No console errors

## 7b. Animation

- [ ] Play: the record spins up in 0.9 s; pause: it slows down in 1.6 s and stops without jumping back
- [ ] With "Platter inertia" off, the record starts and stops immediately
- [ ] Changing the speed in the header changes rotation smoothly, no jump
- [ ] Tonearm moves continuously (no 1-second steps), swings smoothly after a seek or song change
- [ ] Pause: tonearm lifts slightly (bigger shadow), drops back on play
- [ ] Progress bar moves continuously
- [ ] Paused and settled: CPU usage drops (loop stops)

## 8. Settings window

- [ ] Gear icon (top right) opens the settings window
- [ ] Esc, the X button and a click on the dark background close it; focus returns to the gear icon
- [ ] Display → "Modern": dark turntable with rounded corners, green LEDs
- [ ] Display → "Silver": whole page in brushed aluminum, cyan VFD displays, segmented peak meter, red key LEDs, chrome feet
- [ ] Users who had "2000s" selected get "Silver" automatically
- [ ] Display → "Spotify": turntable colors follow the active Spicetify color scheme
- [ ] Toggling "Show stat tiles" / "Show VU meter" hides and shows the tiles and the peak meter card
- [ ] Turntable → fixed RPM changes the rotation speed immediately
- [ ] Turntable → "Reset to defaults" restores all settings, including the finish
- [ ] Settings persist across page reload (`localStorage` key `plattenspieler:settings`)
- [ ] Old installs: previously chosen theme (`plattenspieler-theme`) is kept

## 8b. Click and keyboard

- [ ] Click on the record toggles play/pause (when enabled)
- [ ] Tab to the record, Space/Enter toggles play/pause
- [ ] Tab to the progress bar: Left/Down seek back 5 s, Right/Up forward 5 s, Home jumps to the start, End to the end
- [ ] Tab through the settings window: focus stays inside it until it closes
- [ ] Header speed control (Auto / 33⅓ / 45 / 78) changes the speed and the Speed tile

## 9. Responsive

- [ ] Below 960 px the page switches to one column
- [ ] Below 560 px the page padding and the title get smaller
- [ ] Wide window → turntable stops growing at 720 px, tonearm still sits on the record
- [ ] Narrow window → turntable shrinks with the window, tonearm still sits on the record
- [ ] Below 600 px the settings rows stack vertically

## 10. No album art (edge case)

- [ ] Play track without cover → black vinyl with colored label showing the track name, no errors

## 11. Peak meter

- [ ] Music track: pill shows "track", bars follow the song (quiet intro low, chorus high, breaks drop)
- [ ] Seek to a loud and a quiet part: the bars follow at once
- [ ] Skip to a podcast or local file: pill shows "simulated", no errors in the console
- [ ] Peak lines hold briefly then decay
- [ ] If an analyser is available (pill "live"): bars respond to actual audio, left/right move independently

## 11a. Installer

- [ ] Linux/macOS: `curl -fsSL https://raw.githubusercontent.com/hjorven/spicetify-plattenspieler/master/install.sh | bash` installs, Spotify restarts, app in sidebar
- [ ] Windows: `iwr -useb https://raw.githubusercontent.com/hjorven/spicetify-plattenspieler/master/install.ps1 | iex` does the same
- [ ] Running it again updates without errors
- [ ] Uninstall command removes the app from the sidebar and the `CustomApps` folder

## 12. Stability (Flatpak)

- [ ] Spotify runs several minutes without GPU crash

## 13. Reduced motion

- [ ] With reduced motion turned on in the OS, the record does not rotate and the tonearm jumps to its position

## 14. Browser preview

- [ ] `npm run preview`, then open `dev/preview.html`: the three test tracks play, the buttons switch track, pause,
  remove the cover and simulate "no track", no console errors

---

### Result log

| Date | Version/Commit | Passed? | Notes |
|------|---------------|---------|-------|
|      |               |         |       |
