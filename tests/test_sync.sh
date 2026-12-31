#!/bin/sh
set -eu
rg -q "ipe-player-prog" src/99-tail.html
rg -q "ipe-player-done" src/99-tail.html
rg -q "ipe-course-done" src/99-tail.html
rg -q "ipe-course-done" video/播放器.html
rg -q "publishCourseState" video/播放器.html
rg -q "同步视频" src/00-head.html
echo 'progress sync checks passed'
