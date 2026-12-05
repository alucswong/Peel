
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BUILD_DIR="${BUILD_DIR:-"$ROOT_DIR/build/release"}"
PROJECT="${PROJECT:-"$ROOT_DIR/Peel.xcodeproj"}"
SCHEME="${SCHEME:-Peel}"
CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED_DATA_PATH="$BUILD_DIR/DerivedData"
APP_PATH="$DERIVED_DATA_PATH/Build/Products/$CONFIGURATION/Peel.app"

rm -rf "$DERIVED_DATA_PATH"
mkdir -p "$BUILD_DIR"

xcodebuild build \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination "platform=macOS" \
  -derivedDataPath "$DERIVED_DATA_PATH" \
  CODE_SIGNING_ALLOWED=NO

if [[ ! -d "$APP_PATH" ]]; then
  echo "Build product not found: $APP_PATH" >&2
  exit 1
fi

echo "$APP_PATH"
