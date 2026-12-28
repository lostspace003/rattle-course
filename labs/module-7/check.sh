#!/usr/bin/env bash
# The checker for Lab 7. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab7; F=$LAB/bank/src/main.rt; O=$LAB/build.log
cd "$RATTLE" 2>/dev/null && [ -f "$F" ] || { echo "Run this first: bash start.sh"; exit 1; }
N=0; ok(){ echo "[DONE]  $1"; N=$((N+1)); }; no(){ echo "[TO DO] $1"; echo "        $2"; }
echo; echo "Lab 7: Five holes in the bank"; echo
code(){ sed 's,//.*,,' "$F"; }
fnc(){ code | awk -v n="$1" '$0 ~ "^(pub )?fn "n"[(]"{a=1} a{print} a&&/^}/{exit}'; }
for x in one_more middle account share two_halves main; do [ -n "$(fnc $x)" ] || { echo "The function $x is missing in main.rt. This lab needs it."; exit 1; }; done
fnc middle | tr -d ' \n' | grep -q 'ensures{(low≤result)×(result≤high)}' || { echo "The promise of middle has changed. It is right. Put it back: ensures { (low ≤ result) × (result ≤ high) }"; exit 1; }
code | grep -c '#\[total\]' | grep -qx '[5-9]' || { echo "One of the lines #[total] is missing. Put it back above the function."; exit 1; }
bazel build //lab7/bank > "$O" 2>&1; R=$?
if [ $R != 0 ] && ! grep -q 'has goals that' "$O"; then echo "Rattle can't read your code yet. Its first message:"; echo; grep -m1 -A6 '^error' "$O" | cut -c1-130; exit 1; fi
bad(){ grep -q "\`$1\` has goals" "$O"; }
# main asks main:NAME when a rule of NAME is not kept by our own bank
X="1  The plus";   if bad one_more; then no "$X" "255 coins, and one more. Give it a rule, an if, or a word like saturating_add."; elif ! fnc one_more | grep -qE '\+ *1|_add\( *1'; then no "$X" "It must still count one coin more."; else ok "$X"; fi
X="2  The middle"; if bad middle; then no "$X" "Run: bash ask.sh middle. Don't add the two. And which one is smaller?"; elif ! fnc middle | sed '1,/{ *$/d' | grep -q '/ *2'; then no "$X" "The promise is true, but is it still the middle?"; else ok "$X"; fi
X="3  The box";    if bad account; then no "$X" "Which numbers are allowed? Say it with a rule, or look with an if."; elif ! fnc account | grep -qE 'list *\[|get\('; then no "$X" "It must still give back an account from the list."; else ok "$X"; fi
X="4  The share";  if bad share; then no "$X" "What if nobody comes?"; elif ! fnc share | grep -q 'money */'; then no "$X" "It must still share the money."; else ok "$X"; fi
P=$(fnc two_halves | grep -oE 'prove! *\{[^}]*\}' | tr -d ' ')
X="5  The belief"; if [ -z "$P" ]; then no "$X" "The line with prove! is gone. Then nobody knows what you believe. Put it back, and make it true."
elif bad two_halves; then no "$X" "Run: bash ask.sh two_halves. Rattle knows two numbers where this is wrong. What is true?"; else ok "$X"; fi
echo
if [ $N = 5 ] && [ $R != 0 ]; then echo "The five holes are closed. But the bank breaks one of your new rules, in main. Run: bash ask.sh main"; exit 1; fi
[ $N = 5 ] && { echo "All 5 done. No more holes."; bazel run //lab7/bank 2>/dev/null; } || echo "$N of 5 done."
