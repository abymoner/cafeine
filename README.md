# cafeine

A tiny macOS menu-bar app that keeps your Mac awake on demand — so a coding agent (or any long task) is never interrupted by sleep. Swaps out the `caffeinate -dim` command-line alias for a one-click toggle in the status bar.

No Xcode, no code signing required. Pure Swift + AppKit built with SwiftPM.

## Features

- Menu-bar icon (SF Symbol: cup and saucer) with a green dot when sleep prevention is ON.
- Toggle sleep prevention on/off with a single click.
- Tracks state across launches — if `caffeinate` is already running (e.g. started from your zsh alias), the app reports it as ON when launched.
- No orphaned processes: turning it off kills every `caffeinate` instance cleanly.
- « À propos » popup with the app version and a link to this repository.
- Runs as a menu-bar-only app: no icon in the Dock.

## Requirements

- macOS 11+ (Big Sur, Apple Silicon; uses SF Symbols via AppKit)
- Swift (Command Line Tools is enough — no Xcode needed to build)

## Build & install

### Install from the DMG (recommended)

1. Download `cafeine-1.0.dmg` from the [v1.0 release](https://github.com/abymoner/cafeine/releases/tag/v1.0).
2. Open the DMG and drag `cafeine.app` onto the `Applications` shortcut (or into `/Applications`).
3. Launch `cafeine.app`. The app is not code-signed: if macOS blocks it on first launch, right-click the app and choose **Ouvrir**.

### Build from source

```bash
make build      # compile with swift build -c release
make install    # assemble cafeine.app and copy it into /Applications/
```

Then double-click `/Applications/cafeine.app` to launch it. The icon appears in the menu bar.

Alternatively, use `make start` / `make stop` to control `caffeinate` from the terminal without opening the app:

```bash
make start      # caffeinate -dim &
make stop       # pkill -x caffeinate
```

## Using it

1. Double-click `/Applications/cafeine.app`. A cup icon appears in the menu bar (OFF by default).
2. Click the icon and choose **Activer** to keep the Mac awake, or **Désactiver** to allow sleep again.
3. Choose **Quitter** to leave the app.

If `caffeinate` was already running (for example via your zsh alias), launch the app — it detects this and shows ON with **Désactiver** enabled.

## Configuration

The app records its PID in:

```
~/Library/Application Support/cafeine/caffeinate.pid
```

It is created on start and removed when you turn it off. If no `caffeinate` process is running, a stale PID file is ignored and cleaned up automatically (this also protects against macOS reusing a recycled PID).

## Make targets

| Command          | What it does                                             |
|------------------|----------------------------------------------------------|
| `make build`     | Build the release executable with SwiftPM.               |
| `make icns`      | Generate the app icon (`.build/cafeine.icns`).           |
| `make install`   | Assemble `cafeine.app` and copy it to `/Applications/`.  |
| `make start`     | Launch `caffeinate -dim` detached from the terminal.     |
| `make stop`      | Kill every running `caffeinate` process.                 |
| `make clean`     | Remove `.build`, the local `cafeine.app`, and the install in `/Applications/`. |

To build a distributable DMG, run:

```bash
scripts/make_dmg.sh 1.0    # -> .build/cafeine-1.0.dmg
```

The DMG contains `cafeine.app` and an `Applications` shortcut for drag-install.

## Project layout

```
Package.swift                     SwiftPM manifest (target: cafeine)
Makefile                          build / install / start / stop / clean
Sources/cafeine/CaffeineManager.swift   on/off logic, PID tracking, state detection
Sources/cafeine/CafeineApp.swift        AppKit menu-bar UI (status item + menu)
scripts/make_icon.py / build_icns.py    generate the app icon from the SF Symbol
scripts/make_dmg.sh                    build the release DMG
```

## Notes

- Menu labels are in French by design (Activer / Désactiver / À propos / Quitter); the ON state is shown as a green dot next to the cup.
- This is for personal use only — the app ships unsigned.
