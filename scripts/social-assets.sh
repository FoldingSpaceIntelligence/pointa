#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
OUT="$ROOT/website/assets"

[ -x "$CHROME" ] || { echo "Chrome not found; set CHROME=/path/to/chrome"; exit 1; }

"$CHROME" --headless=new --disable-gpu --no-sandbox --disable-crash-reporter --disable-breakpad \
  --hide-scrollbars --allow-file-access-from-files --user-data-dir="${TMPDIR:-/tmp}/pointat-chrome-profile" \
  --force-device-scale-factor=1 --window-size=1200,630 \
  --screenshot="$OUT/og-launch.png" "file://$ROOT/scripts/social/og-launch.html"

"$CHROME" --headless=new --disable-gpu --no-sandbox --disable-crash-reporter --disable-breakpad \
  --hide-scrollbars --allow-file-access-from-files --user-data-dir="${TMPDIR:-/tmp}/pointat-chrome-profile" \
  --force-device-scale-factor=1 --window-size=1500,500 \
  --screenshot="$OUT/x-header.png" "file://$ROOT/scripts/social/x-header.html"

echo "wrote $OUT/og-launch.png and $OUT/x-header.png"
