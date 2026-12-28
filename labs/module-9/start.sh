#!/usr/bin/env bash
# Lab 9, step 1: puts the work of five AIs, and your own page for promises, inside the Rattle folder.
#   bash start.sh           make it (it never overwrites your work)
#   bash start.sh --reset   begin again (your changes are lost)
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab9
[ -d "$RATTLE/tests/programs" ] || { echo "STOP: Rattle is not in $RATTLE. Do the setup from the course page first."; exit 1; }
if [ -d "$LAB" ] && [ "${1:-}" != --reset ]; then echo "Your lab is already here: $LAB"; echo "To begin again, run: bash start.sh --reset"; exit 0; fi
rm -rf "$LAB"; mkdir -p "$LAB"
for x in a b c d e; do cp -r "$HERE/ai/$x" "$LAB/ai_$x"; done
cp "$HERE/report.txt" "$HERE/promises.txt" "$LAB/"
echo "Ready. Your files are in $LAB"
echo "  ai_a ... ai_e    the work of five AIs"
echo "  report.txt       your report about them"
echo "  promises.txt     your own promises, for part 2"
echo "Next:  cd $RATTLE"
