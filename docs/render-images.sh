#!/usr/bin/env bash
# Render one PNG per layer (light and dark) from docs/index.html for the README.
# Usage: docs/render-images.sh   (needs Google Chrome; override with CHROME=...)
set -euo pipefail

cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
OUT=img
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$OUT"

for theme in light dark; do
  for layer in base num nav mouse sym fun media; do
    # Content height in CSS px: 24 padding + 493 keyboard + 24 padding,
    # plus the layer heading (36) and its gap (16) on every layer but base.
    if [ "$layer" = base ]; then hide='main'; h=541; else hide="header.hero,section.layer:not(#$layer)"; h=593; fi
    page="$TMP/$layer-$theme.html"
    # Show only the chosen keyboard, at a fixed width.
    sed -e "s|<html lang=\"en\">|<html lang=\"en\" data-theme=\"$theme\">|" \
        -e "s|</style>|$hide,.top,nav,footer,.layer p{display:none!important}\
body{margin:0}.hero .kbs{margin-top:0}\
.band{padding:24px 30px}.wrap{max-width:none}.lay{background:var(--bg)}\
.kb{width:1040px;min-width:0;max-width:none;margin:0}</style>|" \
        index.html > "$page"
    # Headless Chrome's viewport is shorter than its window: render tall, then crop
    # from the top (sips treats an offset of 0 as "centre", hence 1).
    "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
      --window-size=1100,800 --virtual-time-budget=4000 \
      --screenshot="$OUT/$layer-$theme.png" "file://$page" 2>/dev/null
    sips --cropToHeightWidth $((h * 2)) 2200 --cropOffset 1 0 "$OUT/$layer-$theme.png" >/dev/null
  done
done
echo "Wrote $(ls "$OUT"/*.png | wc -l | tr -d ' ') images to docs/$OUT"
