#!/usr/bin/env bash
# Lab 2, step 1: makes two small programs to play with, inside the Rattle folder on your computer.
#   bash start.sh           make them (it never overwrites your work)
#   bash start.sh --reset   put both programs back to how they were (your changes in them are lost)
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle
CAT=$RATTLE/tests/programs/cat
LAB=$RATTLE/lab2
[ -f "$CAT/src/main.rt" ] || { echo "STOP: Rattle is not in $RATTLE. Do the setup from the course page first."; exit 1; }
if [ -d "$LAB" ] && [ "${1:-}" != --reset ]; then echo "Your lab is already here: $LAB"; echo "To begin again, run: bash start.sh --reset"; exit 0; fi
for name in messenger mystery; do
  rm -rf "${LAB:?}/$name"; mkdir -p "$LAB/$name"
  cp -r "$CAT/src" "$CAT/specs" "$CAT/proofs" "$CAT/BUILD.bazel" "$LAB/$name/"           # Anthropic's own cat program
  sed -i "s/name = \"cat\"/name = \"$name\"/" "$LAB/$name/BUILD.bazel"                    # with a new name
  sed -i "s/Rattle\.cat\./Rattle.$name./g" "$LAB/$name/proofs/"*.antt
done
cp "$HERE/mystery.rt" "$LAB/mystery/src/main.rt"                                          # one line is wrong in this one
[ -f "$LAB/answers.txt" ] || cp "$HERE/answers.txt" "$LAB/answers.txt"
echo "Ready. Your lab is in $LAB"
echo "Next:  cd $RATTLE"
