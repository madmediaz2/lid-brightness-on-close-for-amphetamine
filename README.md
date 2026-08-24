# lid-brightness-on-close

A tiny macOS daemon that saves battery when you're running [Amphetamine](https://apps.apple.com/app/amphetamine/id937984704) with the lid closed.

## What it's for

[Amphetamine](https://apps.apple.com/app/amphetamine/id937984704) lets you keep a Mac awake with the lid shut — handy when you're AirPlaying audio/video, mirroring or extending your full screen to another display, running a long job, or using the Mac as a headless server. But with the lid closed, the built-in display is normally forced off entirely by macOS, which is fine... except when you *want* the screen active behind the scenes (e.g. AirPlay/screen mirroring, casting, or capture setups) and it stays lit at full brightness, quietly draining your battery for a screen nobody's looking at.

This daemon fixes that: it watches the lid (clamshell) sensor, and only while Amphetamine has an active keep-awake session running, it drops the display brightness to 0 the moment you close the lid. When you open the lid again, it restores your previous brightness automatically. No more paying a full-brightness battery tax for a screen that's face-down on your desk.

- Does nothing unless Amphetamine currently holds an active power assertion (i.e. an actual keep-awake session, not just the app being open).
- Non-destructive: your prior brightness level is saved and restored exactly when you reopen the lid.
- Lightweight: a simple polling loop, no dependencies beyond macOS system tools.

## How it works

- **`dsbrightness.swift`** — a small CLI helper that gets/sets the main display's brightness via the private `DisplayServices` framework.
- **`lid-brightness-watcher.sh`** — polls `ioreg` for `AppleClamshellState` (lid open/closed) once a second. On lid-close, if `pmset -g assertions` shows an active Amphetamine power assertion, it saves the current brightness and sets it to 0. On lid-open, it restores the saved brightness.
- **`com.diaz.lidbrightness.plist`** — a `launchd` LaunchAgent that runs the watcher script as a background daemon, starting at login and restarting if it exits.

## Requirements

- macOS
- [Amphetamine](https://apps.apple.com/app/amphetamine/id937984704) installed
- Swift toolchain (Xcode Command Line Tools) to build `dsbrightness`

## Installation

1. Build the brightness helper:
   ```bash
   swiftc dsbrightness.swift -o dsbrightness
   mkdir -p ~/.local/bin
   mv dsbrightness ~/.local/bin/
   ```
2. Install the watcher script:
   ```bash
   mkdir -p ~/.local/bin
   cp lid-brightness-watcher.sh ~/.local/bin/
   chmod +x ~/.local/bin/lid-brightness-watcher.sh
   ```
3. Install and load the LaunchAgent (edit the paths in the plist first if your username/home directory differs):
   ```bash
   cp com.diaz.lidbrightness.plist ~/Library/LaunchAgents/
   launchctl load ~/Library/LaunchAgents/com.diaz.lidbrightness.plist
   ```

Logs are written to `~/.local/share/lid-brightness/watcher.log` and `watcher.err.log`.

## Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.diaz.lidbrightness.plist
rm ~/Library/LaunchAgents/com.diaz.lidbrightness.plist
rm ~/.local/bin/lid-brightness-watcher.sh ~/.local/bin/dsbrightness
rm -rf ~/.local/share/lid-brightness
```
