#!/bin/sh
# Rebuild the published page from the source fragments in src/.
cd "$(dirname "$0")" || exit 1
cat src/00-head.html src/ch00.html src/ch01.html src/ch02.html src/ch03.html src/ch04.html src/ch05.html \
    src/ch06.html src/ch07.html src/ch08.html src/ch09.html src/ch10.html src/ch11.html src/ch12.html \
    src/ch13.html src/ch14.html src/ch15.html src/ch17.html src/ch18.html src/ch16.html src/ch19.html src/99-tail.html > ipe-course.html
wc -c ipe-course.html
