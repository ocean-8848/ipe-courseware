#!/bin/sh
set -eu
help=$(./scripts/check_course.sh --help)
printf '%s\n' "$help" | grep -q -- '--check-links'
printf '%s\n' "$help" | grep -q -- '--check-freshness'
if CHECK_TODAY=2026-12-30 MAX_AGE_DAYS=0 ./scripts/check_course.sh --check-freshness >/dev/null 2>&1; then
  echo 'FAIL: stale content was accepted' >&2
  exit 1
fi
echo 'check option tests passed'
