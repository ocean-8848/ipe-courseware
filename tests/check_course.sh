#!/bin/sh
set -eu
[ -f course-manifest.txt ] || { echo 'FAIL: course-manifest.txt missing' >&2; exit 1; }
[ -x scripts/check_course.sh ] || { echo 'FAIL: scripts/check_course.sh missing or not executable' >&2; exit 1; }
./scripts/check_course.sh
