#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
  echo "Usage: bash gtk2-main-geometry-smoke.sh X11_WINDOW_ID" >&2
  exit 2
fi

log=$(mktemp)
trap 'rm -f "$log"' EXIT HUP INT TERM
status=0
timeout 4s xev -id "$1" -event structure >"$log" 2>&1 || status=$?
if [ "$status" -ne 124 ]; then
  cat "$log" >&2
  echo "xev exited unexpectedly: $status" >&2
  exit 1
fi

count=$(grep -c '^ConfigureNotify event' "$log" || true)
echo "Native ConfigureNotify events during four idle seconds: $count"
if [ "$count" -gt 2 ]; then
  echo "The main window is not geometrically stable." >&2
  exit 1
fi
