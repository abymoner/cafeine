#!/bin/sh
# Build a distributable DMG from the local cafeine.app bundle.
# Usage: scripts/make_dmg.sh [version]   (default: 1.0)
set -eu

VERSION="${1:-1.0}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DMG="$ROOT/.build/cafeine-$VERSION.dmg"
STAGE="$ROOT/.build/dmg-root"

cd "$ROOT"
make install >/dev/null

rm -rf "$STAGE"
mkdir -p "$STAGE"
cp -R cafeine.app "$STAGE/"
ln -s /Applications "$STAGE/Applications"

rm -f "$DMG"
hdiutil create -volname "cafeine" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
hdiutil verify "$DMG" >/dev/null
rm -rf "$STAGE"
echo "DMG prêt : $DMG"
