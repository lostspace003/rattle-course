#!/usr/bin/env bash
# Shows what Rattle still asks you, without the lines from the build tool.
#   bash ask.sh           everything
#   bash ask.sh larger    only what is about larger
export PATH="$HOME/bin:$PATH"; cd "${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle" || exit 1
[ -d lab6/bank ] || { echo "Run this first: bash start.sh"; exit 1; }
if bazel build //lab6/bank > lab6/build.log 2>&1; then echo "Rattle has no more questions."; exit 0; fi
sed -n '/^error/,$p' lab6/build.log | grep -vE '^(INFO|ERROR|Use --|Target|found )' | awk -v w="${1:-}" 'BEGIN{RS="";ORS="\n\n"} {b=$0; if(b ~ /^error/){if(k!="")print k; k=""; if(w==""||index(b,w)) k=b} else if(k!="") k=k "\n\n" b} END{if(k!="")print k}' | cut -c1-150
