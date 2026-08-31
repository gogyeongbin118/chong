#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/20_산출물/2026-W36/01_카드/png"
HTML="$ROOT/render"
CHROME="${CHROME:-google-chrome}"

mkdir -p "$OUT"

render() {
  local id="$1"
  local html="$HTML/${id}.html"
  local png="$OUT/${id}.png"
  local udir
  udir="$(mktemp -d /tmp/chrome-card-XXXX)"
  timeout 20 "$CHROME" \
    --headless=new \
    --no-sandbox \
    --disable-gpu \
    --disable-dev-shm-usage \
    --hide-scrollbars \
    --user-data-dir="$udir" \
    --force-device-scale-factor=1 \
    --window-size=1080,1350 \
    --screenshot="$png" \
    "file://${html}" || true
  rm -rf "$udir"
  python3 - "$png" <<'PY'
import os, struct, sys
p = sys.argv[1]
if not os.path.exists(p) or os.path.getsize(p) < 1000:
    sys.exit(f"missing or tiny: {p}")
with open(p, "rb") as f:
    data = f.read(32)
w, h = struct.unpack(">II", data[16:24])
print(f"{p}: {w}x{h} ({os.path.getsize(p)} bytes)")
if (w, h) != (1080, 1350):
    sys.exit(f"bad size {w}x{h}")
PY
}

# 02 is already passed — do not render.
# 05/07 wait for locked Photo Korea / 수유시장 4:5 files.
for id in 01 03 04 06 08 09 10; do
  echo "render $id"
  render "$id"
done
