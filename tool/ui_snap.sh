#!/usr/bin/env bash
# Visual self-check of one screen, once after finishing UI edits:
#   PREVIEW_TARGET=decks_screen bash tool/ui_snap.sh        (also: dashboard_screen)
# Writes /tmp/preview_rtl.png (ar) and /tmp/preview_ltr.png (en), 390x844 at dpr 1.0, with the
# real app fonts, and prints a Geometry & Layout Audit (overflow, clipped text, x/y/w/h, overlaps).
# Delete /tmp/preview_*.png before committing. No Flutter (e.g. Termux): runs tool/ui_xray.py only.
set -uo pipefail
cd "$(dirname "$0")/.."

for d in "${FLUTTER_ROOT:-}" "$HOME/flutter" "$HOME/development/flutter" /opt/fl/flutter /tmp/claude-0/sdk/flutter /data/data/com.termux/files/home/flutter; do
  if [ -n "$d" ] && [ -x "$d/bin/flutter" ]; then export PATH="$d/bin:$PATH"; break; fi
done

if ! command -v flutter >/dev/null 2>&1; then
  echo "ui_snap: flutter is not installed here (Termux?): no PNG preview, running the fast lint instead."
  python3 tool/ui_xray.py
  exit 0
fi

: "${PREVIEW_TARGET:?Set PREVIEW_TARGET, e.g. PREVIEW_TARGET=decks_screen bash tool/ui_snap.sh}"
export PREVIEW_TARGET PREVIEW_OUT="${PREVIEW_OUT:-/tmp}"

log="$(mktemp)"
flutter test test/preview/ui_preview_test.dart --reporter expanded >"$log" 2>&1
status=$?
sed -n '/===== Geometry/,/^$/p' "$log"
if [ $status -ne 0 ]; then
  echo "ui_snap: the preview test failed (last lines):"
  grep -v "^\s*$" "$log" | tail -n 25
  rm -f "$log"
  exit $status
fi
rm -f "$log"
ls -1 "$PREVIEW_OUT"/preview_rtl.png "$PREVIEW_OUT"/preview_ltr.png
echo "Inspect the PNGs, fix defects, then: rm $PREVIEW_OUT/preview_*.png"
