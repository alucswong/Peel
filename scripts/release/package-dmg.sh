
#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 /path/to/Peel.app [version]" >&2
  exit 64
fi

APP_PATH="$1"
VERSION="${2:-${VERSION:-}}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DIST_DIR="${DIST_DIR:-"$ROOT_DIR/dist"}"
STAGING_DIR="$(mktemp -d "${TMPDIR:-/tmp}/peel-dmg.XXXXXX")"

cleanup() {
  rm -rf "$STAGING_DIR"
}
trap cleanup EXIT

if [[ ! -d "$APP_PATH" ]]; then
  echo "App not found: $APP_PATH" >&2
  exit 66
fi

if [[ -z "$VERSION" ]]; then
  VERSION="dev"
fi

mkdir -p "$DIST_DIR"

cp -R "$APP_PATH" "$STAGING_DIR/Peel.app"
ln -s /Applications "$STAGING_DIR/Applications"

DMG_PATH="$DIST_DIR/Peel-$VERSION.dmg"
rm -f "$DMG_PATH" "$DMG_PATH.sha256"

hdiutil create \
  -volname "Peel" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

shasum -a 256 "$DMG_PATH" > "$DMG_PATH.sha256"

echo "$DMG_PATH"
