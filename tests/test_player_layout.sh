#!/usr/bin/env bash
set -euo pipefail

player="$(dirname "$0")/../video/播放器.html"

for marker in \
  '--side:300px' \
  'data-lay="s"' \
  'data-lay="v"' \
  'data-lay="d"' \
  'id="split"' \
  'id="scenes"' \
  'id="fText"' \
  'id="fDeck"' \
  'ipe-player-prog' \
  'ipe-course-done'; do
  grep -Fq -- "$marker" "$player" || {
    echo "missing player layout marker: $marker" >&2
    exit 1
  }
done
