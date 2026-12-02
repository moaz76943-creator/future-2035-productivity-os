#!/usr/bin/env bash
# Source it: `. tool/flutter_env.sh`. Finds Flutter at a FIXED path and reuses it; never downloads.
# Order: $FLUTTER_ROOT, /opt/fl/flutter, /tmp/claude-0/sdk/flutter (cloud session cache).
for d in "${FLUTTER_ROOT:-}" /opt/fl/flutter /tmp/claude-0/sdk/flutter; do
  if [ -n "$d" ] && [ -x "$d/bin/flutter" ]; then
    export PATH="$d/bin:$PATH"
    git config --global --get-all safe.directory | grep -qx "$d" || git config --global --add safe.directory "$d"
    return 0 2>/dev/null || exit 0
  fi
done
echo "Flutter not found. Do not download it in a session unless the owner asks; CI has it." >&2
return 1 2>/dev/null || exit 1
