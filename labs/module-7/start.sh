#!/usr/bin/env bash
# Lab 7, step 1: puts the bank with five holes inside the Rattle folder on your computer.
#   bash start.sh           make it (it never overwrites your work)
#   bash start.sh --reset   begin again (your changes are lost)
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab7
[ -d "$RATTLE/tests/programs" ] || { echo "STOP: Rattle is not in $RATTLE. Do the setup from the course page first."; exit 1; }
if [ -d "$LAB" ] && [ "${1:-}" != --reset ]; then echo "Your lab is already here: $LAB"; echo "To begin again, run: bash start.sh --reset"; exit 0; fi
mkdir -p "$LAB/bank/src" "$LAB/bank/proofs"
cp "$HERE/bank.rt" "$LAB/bank/src/main.rt"; cp "$HERE/auto.antt" "$LAB/bank/proofs/Lib.antt"
printf 'load("//bazel:rules.bzl", "rattle_binary")\n\nrattle_binary(\n    name = "bank",\n    deps = ["//library/std"],\n)\n' > "$LAB/bank/BUILD.bazel"
echo "Ready. Your files are in $LAB/bank"
echo "  src/main.rt   the bank"
echo "Next:  cd $RATTLE"
