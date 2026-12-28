#!/usr/bin/env bash
# Shows what Rattle still asks you, without the lines from the build tool.
#   bash ask.sh           everything
#   bash ask.sh middle    only what is about middle
export PATH="$HOME/bin:$PATH"; cd "${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle" || exit 1
[ -d lab7/bank ] || { echo "Run this first: bash start.sh"; exit 1; }
if bazel build //lab7/bank > lab7/build.log 2>&1; then echo "Rattle finds no more holes."; exit 0; fi
sed -n '/^error/,$p' lab7/build.log | grep -vE '^(INFO|ERROR|Use --|Target|found )' | awk -v w="${1:-}" 'BEGIN{RS="";ORS="\n\n"} {b=$0; if(b ~ /^error/){if(k!="")print k; k=""; if(w==""||index(b,w)) k=b} else if(k!="") k=k "\n\n" b} END{if(k!="")print k}' | cut -c1-150
