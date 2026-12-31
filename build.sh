#!/bin/sh
# Rebuild the published page from the source fragments listed in the manifest.
cd "$(dirname "$0")" || exit 1
manifest=${COURSE_MANIFEST:-course-manifest.txt}
[ -f "$manifest" ] || { echo "missing $manifest" >&2; exit 1; }
./scripts/check_course.sh --check-freshness
set -- $(sed '/^[[:space:]]*#/d;/^[[:space:]]*$/d' "$manifest")
cat src/00-head.html "$@" src/99-tail.html > ipe-course.html
wc -c ipe-course.html
