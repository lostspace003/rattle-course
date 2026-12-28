#!/usr/bin/env bash
# Shows what an inspector needs from one AI's work: bash look.sh a      (add  code  to see the code too)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; L=$RATTLE/lab9/ai_${1:-}
[ -n "${1:-}" ] && [ -d "$L" ] || { echo "Say which AI: bash look.sh a   (or b, c, d, e)"; exit 1; }
echo; echo "=== AI $1: the build file"; grep -vE '^$|^load' "$L/BUILD.bazel"
echo; echo "=== AI $1: the promises"; awk '/^fn transfer/{a=1} a&&/^\{/{exit} a' "$L/src/main.rt"
echo; echo "=== AI $1: the dictionary"; sed -n '/^-- All the money/,$p' "$L/specs/Lib.antt" | grep -vE '^$|^--'
[ "${2:-}" = code ] && { echo; echo "=== AI $1: the code"; awk '/^fn transfer/{a=1} a&&/^\{/{b=1} b; b&&/^\}/{exit}' "$L/src/main.rt"; }
echo
