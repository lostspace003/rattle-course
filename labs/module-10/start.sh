#!/usr/bin/env bash
# The final project, step 1: puts the gate inside the Rattle folder on your computer.
#   bash start.sh           make it (it never overwrites your work)
#   bash start.sh --reset   begin again (your changes are lost)
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab10
[ -d "$RATTLE/tests/programs" ] || { echo "STOP: Rattle is not in $RATTLE. Do the setup from the course page first."; exit 1; }
command -v python3 >/dev/null || { echo "STOP: python3 is missing. Install it with: sudo apt install python3"; exit 1; }
if [ -d "$LAB" ] && [ "${1:-}" != --reset ]; then echo "Your project is already here: $LAB"; echo "To begin again, run: bash start.sh --reset"; exit 0; fi
rm -rf "$LAB"; mkdir -p "$LAB/gate/src" "$LAB/gate/specs" "$LAB/gate/proofs"
cp "$HERE/gate.rt" "$LAB/gate/src/main.rt"; cp "$HERE/specs.antt" "$LAB/gate/specs/Lib.antt"; cp "$HERE/auto.antt" "$LAB/gate/proofs/Lib.antt"
cp "$HERE/agent.py" "$HERE/attack.py" "$LAB/"
printf 'load("//bazel:rules.bzl", "rattle_binary")\n\nrattle_binary(\n    name = "gate",\n    deps = ["//library/std"],\n)\n' > "$LAB/gate/BUILD.bazel"
echo "Ready. Your files are in $LAB"
echo "  gate/src/main.rt      the gate, with its promises"
echo "  gate/specs/Lib.antt   the dictionary"
echo "  agent.py              the clerk: friendly, and very easy to trick"
echo "  attack.py             eight customers with bad ideas"
echo "Next:  cd $RATTLE"
