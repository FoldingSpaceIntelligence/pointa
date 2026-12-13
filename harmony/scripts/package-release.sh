#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TOOLS_DIR="${HARMONY_TOOLS_DIR:-/tmp/harmony-command-line-tools/command-line-tools}"
SDK_DIR="$TOOLS_DIR/sdk"
VERSION="$(
  node -e "const fs=require('fs');const value=fs.readFileSync('$ROOT_DIR/AppScope/app.json5','utf8');process.stdout.write(value.match(/\"versionName\"\\s*:\\s*\"([^\"]+)\"/)[1])"
)"

cd "$ROOT_DIR"
DEVECO_SDK_HOME="$SDK_DIR" \
  "$TOOLS_DIR/bin/hvigorw" assembleHap \
  --mode module \
  -p product=default \
  -p module=entry@default \
  -p buildMode=release \
  --no-daemon

SOURCE="$ROOT_DIR/entry/build/default/outputs/default/entry-default-unsigned.hap"
DEST_DIR="$ROOT_DIR/dist"
DEST="$DEST_DIR/pointa-harmony-$VERSION-unsigned.hap"

mkdir -p "$DEST_DIR"
cp "$SOURCE" "$DEST"
if command -v sha256sum >/dev/null 2>&1; then
  (cd "$DEST_DIR" && sha256sum "$(basename "$DEST")" > "$(basename "$DEST").sha256")
else
  (cd "$DEST_DIR" && shasum -a 256 "$(basename "$DEST")" > "$(basename "$DEST").sha256")
fi
cat "$DEST.sha256"
