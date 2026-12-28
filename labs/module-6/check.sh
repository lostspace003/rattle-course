#!/usr/bin/env bash
# The checker for Lab 6. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab6; F=$LAB/bank/src/main.rt; P=$LAB/bank/proofs/Lib.antt; W=$LAB/bank/specs/Lib.antt; O=$LAB/build.log
cd "$RATTLE" 2>/dev/null && [ -f "$F" ] && [ -f "$P" ] || { echo "Run this first: bash start.sh"; exit 1; }
N=0; ok(){ echo "[DONE]  $1"; N=$((N+1)); }; no(){ echo "[TO DO] $1"; echo "        $2"; }
echo; echo "Lab 6: Answer the detective"; echo
code(){ sed 's,--.*,,' "$P"; }
code | grep -q default_tactic && { echo "The helper for everything is switched on again. Take the line with default_tactic away."; exit 1; }
cmp -s <(grep -E 'requires|ensures' "$F") <(grep -E 'requires|ensures' "$HERE/bank.rt") || { echo "A promise in main.rt has changed. In this lab the promises are right. Put them back."; exit 1; }
cmp -s "$W" "$HERE/specs.antt" || { echo "The dictionary (specs/Lib.antt) has changed. In this lab it is right. Put it back."; exit 1; }
bazel build //lab6/bank > "$O" 2>&1; R=$?
grep -q 'rests on the axiom' "$O" && { echo "You wrote an axiom: trust me. Rattle doesn't, and I don't either. Take it away."; exit 1; }
# a text that Rattle can't read at all: it then never reaches the questions
if [ $R != 0 ] && ! grep -qE "this hole needs|the goal does not follow|the goal may hold|doesn't answer" "$O"; then echo "Rattle can't read your answers yet. Its first message:"; echo; grep -m1 -A6 '^error' "$O" | cut -c1-130; grep -q 'line stands at the top of its file' "$O" && { echo; echo "Move the line with from to the top of the file, to the other from lines."; }; exit 1; fi
# bad NAME : is there an error inside the answer NAME, or no answer at all?
lines(){ awk -v n="$1" '$0 ~ "^pub "n" "{a=NR} a&&!b&&NR>a&&/^(pub |-- PART|from )/{b=NR} END{if(a)print a, (b?b:NR+1)}' "$P"; }
bad(){ [ $R = 0 ] && return 1; set -- $(lines "$1"); [ -z "${1:-}" ] && return 0
  for l in $(grep -oE 'lab6/bank/proofs/Lib.antt:[0-9]+' "$O" | sed 's/.*://'); do [ "$l" -ge "$1" ] && [ "$l" -lt "$2" ] && return 0; done; return 1; }
answer(){ set -- $(lines "$1"); [ -n "${1:-}" ] && sed -n "$1,$(($2-1))p" "$P" | sed 's,--.*,,'; }
hole(){ answer "$1" | tail -n +2 | grep -q '?'; }
X="A  The larger number"; if hole larger-returns; then no "$X" "There is still a question mark in your answer. Run: bash ask.sh larger"; elif bad larger-returns; then no "$X" "Rattle doesn't accept this answer yet. Run: bash ask.sh larger"; else ok "$X"; fi
X="B  Without the helper"; if hole rest-overflow_sub-result; then no "$X" "There is still a question mark. What does Rattle need, and who promised it already?"
elif answer rest-overflow_sub-result | grep -qE 'grind|omega|search|cc'; then no "$X" "It works with a helper, yes. But try it with one fact from the table: known. ..."
elif bad rest-overflow_sub-result || bad rest-returns; then no "$X" "Rattle doesn't accept this fact. Run: bash ask.sh rest"; else ok "$X"; fi
X="C  The answer that doesn't exist"; if bad smaller-returns; then no "$X" "The goal does not follow. Run: bash ask.sh smaller, and look at the numbers. Then look at the code."; else ok "$X"; fi
X="D  Open the book"; if bad fee-returns; then no "$X" "The goal may hold. The helper sees the word fee, but not what it means."; else ok "$X"; fi
X="E  The answer that is missing"; if [ -z "$(lines main-rest-left-requires)" ] ; then no "$X" "Run: bash ask.sh main. At the end, Rattle shows you the lines that you need."; elif bad main-rest-left-requires; then no "$X" "Rattle doesn't accept these lines yet. Run: bash ask.sh main"; else ok "$X"; fi
if [ $N = 5 ] && [ $R != 0 ]; then echo; echo "All parts look right, but the bank doesn't build. Run: bash ask.sh"; exit 1; fi
echo; [ $N = 5 ] && { echo "All 5 done. The detective has no more questions."; bazel run //lab6/bank 2>/dev/null; } || echo "$N of 5 done."
