# AGENTS.md

Guidance for agents working on the `cafeine` repository.

## Issues and workflow

- Open a GitHub issue for every workstream task, and reference its number in commit messages (`Refs #N`).
- Prefix issue titles with a type: `feat:`, `fix:`, `improve:`, `docs:`, etc.
- Before closing an issue, tick every checkbox in its body.
- Close an issue only after the work is pushed and the owner has approved.
- The `tasks/` folder (workstream task plans) exists only on `dev`, never on `main`.
- When finishing a task, review whether any important, reusable knowledge emerged — workflow rules, environment gotchas, or project conventions — and add it to this file if it belongs here. Keep entries short and do not duplicate existing rules.

## Project

- `cafeine` is a small macOS menu-bar app (Swift + AppKit, Swift Package Manager, no Xcode project) that prevents the Mac from sleeping by spawning `/usr/bin/caffeinate -dim`.
- Build: `swift build -c release`.
- Install to `/Applications`: `make install` (kills nothing itself; stop a running instance first with `pkill -x cafeine`).
- The app tracks its caffeinate PID in `~/Library/Application Support/cafeine/caffeinate.pid`.

## Environment gotchas

- `screencapture` fails in this environment ("could not create image from display") because the Factory app lacks Screen Recording permission. Visual evidence via native capture is not available; note this rather than retrying.
- `applicationWillTerminate` runs only on a normal Quit, not on `SIGTERM` (`kill`/`pkill`). A `SIGTERM`-driven quit leaves an orphaned `caffeinate`; verify cleanup with `pgrep -x caffeinate` after quitting.
- Do not run heavy `swift build`/test commands concurrently; this machine is shared with other agents.

## Project conventions

- The status-bar cup and the bundle icon must stay the same SF Symbol (`cup.and.saucer.fill`). `scripts/make_icon.py` renders it to PNGs (via a Swift helper compiled on the fly) that `scripts/build_icns.py` packs into `.build/cafeine.icns`.
- The « À propos » `NSAlert` shows the status-bar cup as `alert.icon` and the app version read from `CFBundleShortVersionString`; keep icon and version consistent with the bundle.

## Release procedure

- Build the DMG: `scripts/make_dmg.sh <version>` produces `.build/cafeine-<version>.dmg` (cafeine.app + an `Applications` shortcut), verified with `hdiutil verify`.
- Publish with the GitHub CLI: `gh release create v<version> .build/cafeine-<version>.dmg --title "cafeine v<version>" --notes "..."`.
- Check `gh auth status` before publishing; the app is unsigned, so the release notes must mention the right-click → Ouvrir workaround.
- First release: v1.0 → https://github.com/abymoner/cafeine/releases/tag/v1.0
