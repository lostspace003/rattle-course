#!/usr/bin/env bash
# The checker for Lab 2. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab2; CAT=$RATTLE/tests/programs/cat
cd "$RATTLE" 2>/dev/null && [ -d "$LAB" ] || { echo "Run this first: bash start.sh"; exit 1; }
N=0; ok(){ echo "[DONE]  $1"; N=$((N+1)); }; no(){ echo "[TO DO] $1"; echo "        $2"; }
answer(){ sed -n "s/^ *$1 *= *//p" "$LAB/answers.txt" | tr -d ' \r' | tail -1; }
same(){ for d in specs proofs; do diff -q <(cd "$CAT/$d" && cat *.antt) <(cd "$LAB/$1/$d" && cat *.antt | sed "s/Rattle\.$1\./Rattle.cat./g") >/dev/null || return 1; done; }
proved(){ bazel build "//lab2/$1" >/dev/null 2>&1; }
works(){ [ "$(echo hello | bazel run "//lab2/$1" 2>/dev/null)" = hello ]; }

echo; echo "Lab 2: Break the messenger"; echo
if ! same messenger; then no "A  Run the messenger" "The specs or proofs folder was changed. Only change src/main.rt. To begin again: bash start.sh --reset"
elif ! proved messenger; then no "A  Run the messenger" "Rattle refuses it right now. Undo your change in lab2/messenger/src/main.rt."
elif works messenger; then ok "A  The messenger is proved, and it works"; else no "A  Run the messenger" "It is proved, but hello did not come back."; fi
[ "$(answer B)" = 2 ] && ok "B  You read the message" || no "B  Read the message" "Write your answer in lab2/answers.txt, after B ="
[ "$(answer C)" = 1 ] && ok "C  You know why the lie was refused" || no "C  Catch the lie" "Write your answer in lab2/answers.txt, after C ="
if ! same mystery; then no "D  Solve the mystery" "You changed the promise or the proof. Put it back: only src/main.rt has the mistake."
elif ! proved mystery; then no "D  Solve the mystery" "Rattle still refuses it. Read the first error again."
elif works mystery; then ok "D  Mystery solved, and proved"; else no "D  Solve the mystery" "It is proved, but hello did not come back."; fi
echo; [ $N = 4 ] && echo "All 4 done. You broke it, and you understood why." || echo "$N of 4 done."
