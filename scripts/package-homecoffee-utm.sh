#!/usr/bin/env bash
# Packages bundle/HomeCoffee.utm (config.plist + Data/disk.img) into build/HomeCoffee.utm.zip for UTM's Apple Virtualization backend.
# Apple Virtualization runs only aarch64 guests on Apple Silicon hosts. Run on macOS or Linux with the bundle already populated.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$REPO/bundle/HomeCoffee.utm"
OUT_DIR="$REPO/build"
OUT="$OUT_DIR/HomeCoffee.utm.zip"

[ -f "$SRC/config.plist" ] || { echo "missing $SRC/config.plist" >&2; exit 1; }
[ -f "$SRC/Data/disk.img" ] || { echo "missing $SRC/Data/disk.img (run scripts/build-utm.sh first)" >&2; exit 1; }

if command -v plutil >/dev/null 2>&1; then
  plutil -lint "$SRC/config.plist"
else
  python3 -c 'import plistlib,sys; plistlib.load(open(sys.argv[1],"rb")); print("config.plist parses")' "$SRC/config.plist"
fi

mkdir -p "$OUT_DIR"
rm -f "$OUT"
(cd "$REPO/bundle" && zip -r -X -q "$OUT" HomeCoffee.utm)
echo "packaged: $OUT"
ls -lh "$OUT"
