#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

mode=static
case "${1:-}" in
  --check-links) mode=links ;;
  --check-freshness) mode=freshness ;;
  --help|-h)
    echo 'usage: scripts/check_course.sh [--check-freshness|--check-links]'
    echo '  --check-freshness  fail when data-asof is older than MAX_AGE_DAYS (default 45)'
    echo '  --check-links      request every external HTTP(S) source link'
    exit 0
    ;;
  '') ;;
  *) echo "unknown option: $1" >&2; exit 2 ;;
esac
manifest=${COURSE_MANIFEST:-course-manifest.txt}
[ -f "$manifest" ] || { echo "missing $manifest" >&2; exit 1; }
files=$(sed '/^[[:space:]]*#/d;/^[[:space:]]*$/d' "$manifest")
[ -n "$files" ] || { echo 'manifest is empty' >&2; exit 1; }
for file in $files; do
  [ -f "$file" ] || { echo "missing manifest file: $file" >&2; exit 1; }
done
ids=$(rg -o 'id="ch-[0-9]+"' $files | sed 's/.*id="//;s/"//' | sort)
[ "$(printf '%s\n' "$ids" | uniq -d)" = '' ] || { echo 'duplicate chapter ids' >&2; exit 1; }
targets=$(rg -o 'href="#ch-[0-9]+' $files | sed 's/.*href="#//' | sort -u)
chapters=$(printf '%s\n' "$ids" | sort -u)
tmpdir=${TMPDIR:-/tmp}/ipe-course-check.$$
mkdir "$tmpdir"
trap 'rm -rf "$tmpdir"' EXIT HUP INT TERM
printf '%s\n' "$targets" > "$tmpdir/targets"
printf '%s\n' "$chapters" > "$tmpdir/chapters"
missing=$(comm -23 "$tmpdir/targets" "$tmpdir/chapters")
[ "$missing" = '' ] || { echo "missing internal chapter targets: $missing" >&2; exit 1; }
asof_count=$(rg -c 'data-asof="[0-9]{4}-[0-9]{2}-[0-9]{2}"' $files | awk -F: '{s+=$2} END{print s+0}')
[ "$asof_count" -gt 0 ] || { echo 'no dated live content found' >&2; exit 1; }

if [ "$mode" = freshness ]; then
  today=${CHECK_TODAY:-$(date +%F)}
  max_age=${MAX_AGE_DAYS:-45}
  to_epoch() {
    date -d "$1" +%s 2>/dev/null || date -j -f '%Y-%m-%d' "$1" +%s
  }
  today_epoch=$(to_epoch "$today") || { echo "invalid CHECK_TODAY: $today" >&2; exit 2; }
  stale=0
  dates=$(rg -o 'data-asof="[0-9]{4}-[0-9]{2}-[0-9]{2}"' $files | sed 's/.*data-asof="//;s/"//' | sort -u)
  for asof in $dates; do
    asof_epoch=$(to_epoch "$asof") || { echo "invalid data-asof: $asof" >&2; exit 1; }
    age=$(( (today_epoch - asof_epoch) / 86400 ))
    if [ "$age" -lt 0 ] || [ "$age" -gt "$max_age" ]; then
      echo "stale or future data-asof=$asof (age=${age}d, limit=${max_age}d)" >&2
      stale=1
    fi
  done
  [ "$stale" -eq 0 ] || exit 1
fi

if [ "$mode" = links ]; then
  timeout=${LINK_TIMEOUT:-12}
  urls=$(rg -o --no-filename 'https?://[^" <>)]+' $files | sed 's/&amp;/\&/g' | sort -u)
  failed=0
  for url in $urls; do
    code=$(curl -L -sS -o /dev/null --max-time "$timeout" -w '%{http_code}' "$url" || true)
    case "$code" in
      2??|3??) ;;
      *) echo "broken link [$code] $url" >&2; failed=1 ;;
    esac
  done
  [ "$failed" -eq 0 ] || exit 1
fi

echo "course checks passed: $(printf '%s\n' "$files" | wc -l | tr -d ' ') source files, $asof_count dated blocks"
