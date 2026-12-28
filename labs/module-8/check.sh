#!/usr/bin/env bash
# The checker for Lab 8. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab8; F=$LAB/bank/src/main.rt; V=$LAB/bank/proofs/Invariants.antt; O=$LAB/build.log
cd "$RATTLE" 2>/dev/null && [ -f "$F" ] && [ -f "$V" ] || { echo "Run this first: bash start.sh"; exit 1; }
N=0; ok(){ echo "[DONE]  $1"; N=$((N+1)); }; no(){ echo "[TO DO] $1"; echo "        $2"; }
echo; echo "Lab 8: Three loops"; echo
cmp -s <(grep -E 'requires|ensures|#\[total\]' "$F") <(grep -E 'requires|ensures|#\[total\]' "$HERE/bank.rt") || { echo "A promise or a #[total] in main.rt has changed. In this lab they are right. Put them back."; exit 1; }
cmp -s "$LAB/bank/specs/Lib.antt" "$HERE/specs.antt" || { echo "The dictionary (specs/Lib.antt) has changed. In this lab it is right. Put it back."; exit 1; }
# only loop 2 has a bug: the code of the other two stays
fnc(){ awk -v n="$1" '$0 ~ "^fn "n"[(]"{a=1} a{print} a&&/^}/{exit}' "$2" | sed 's,//.*,,' | tr -d ' \n'; }
for x in save bank_total; do [ "$(fnc $x "$F")" = "$(fnc $x "$HERE/bank.rt")" ] || { echo "You changed the code of $x. This code is right. Repair the sentence, not the code."; exit 1; }; done
fnc pay_back "$F" | grep -q 'whileleft>0{' || { echo "The loop in pay_back is gone. Repair it, but keep it: while left > 0"; exit 1; }
bazel build //lab8/bank > "$O" 2>&1; R=$?
if [ $R != 0 ] && ! grep -q 'has goals that' "$O"; then echo "Rattle can't read your files yet. Its first message:"; echo; grep -m1 -A6 '^error' "$O" | cut -c1-130; exit 1; fi
part(){ awk -v n="\`$1\` has goals" 'index($0,n){a=1;print;next} /^error/{a=0} a' "$O"; }
goal(){ part "$1" | grep -q "goal $2"; }
X="1  Coins: a sentence that says enough"
if ! part save | grep -q .; then ok "$X"; elif goal save 'loop-day-init'; then no "$X" "Your sentence isn't true at the start: day 0, coins 0. Run: bash ask.sh save"
elif goal save 'loop-day-preserved'; then no "$X" "It breaks in a round. Run: bash ask.sh save, and look at the numbers."; else no "$X" "It's true, but too weak. What do the coins have to do with the day?"; fi
X="2  Debt: a candle, and a bug"
if ! part pay_back | grep -q .; then ok "$X"; elif grep -A6 '^pay_back = record' "$V" | grep -qE 'measure = λ now\. *[0-9]+ *;'; then no "$X" "The candle is a fixed number. Take one that gets smaller in every round."
elif goal pay_back 'loop-left-preserved'; then no "$X" "The sentence is right, so look at the code. The debt goes down. What about the month?"; elif goal pay_back 'loop-left-smaller'; then no "$X" "There is a round where your candle doesn't get smaller. Look at the code: when does nothing happen to it?"; else no "$X" "Run: bash ask.sh pay_back"; fi
X="3  The bank: the bag and the rest"
if ! part bank_total | grep -q .; then ok "$X"; else no "$X" "What is in the bag, plus what is still in the list. Together, that is always ... ?"; fi
echo; [ $N = 3 ] && [ $R = 0 ] && { echo "All 3 done. Your loops can run as long as they like."; bazel run //lab8/bank 2>/dev/null; } || echo "$N of 3 done."
