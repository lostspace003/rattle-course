#!/usr/bin/env bash
# The checker for Lab 5. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab5; F=$LAB/bank/src/main.rt; W=$LAB/bank/specs/Lib.antt
cd "$RATTLE" 2>/dev/null && [ -f "$F" ] && [ -f "$W" ] || { echo "Run this first: bash start.sh"; exit 1; }
N=0; ok(){ echo "[DONE]  $1"; N=$((N+1)); }; no(){ echo "[TO DO] $1"; echo "        $2"; }
mkdir -p "$LAB/try"
# try NAME SPECFILE : builds the program that stands on standard input. 0 passes, 1 refused, 2 doesn't build
try(){ d=$LAB/try/$1; mkdir -p "$d/src" "$d/proofs" "$d/specs"; cp "$HERE/auto.antt" "$d/proofs/Lib.antt"; cp "$2" "$d/specs/Lib.antt"; cat > "$d/src/main.rt"
  sed "s/name = \"bank\"/name = \"$1\"/" "$LAB/bank/BUILD.bazel" > "$d/BUILD.bazel"
  bazel build "//lab5/try/$1" > "$LAB/try/$1.log" 2>&1 && return 0
  grep -q "that its tactic doesn't prove\|goals that proofs/" "$LAB/try/$1.log" && return 1; return 2; }
broken(){ no "$1" "This doesn't build. The first message:"; grep -m1 -A4 '^error' "$LAB/try/$2.log" | cut -c1-110 | sed 's/^/        /'; }
# one function with a promise about one word: word NAME BODY PROMISE
word(){ printf '#[total]\nfn %s(amount: u64) -> u64\n    ensures { %s }\n{\n    %s\n}\n\n#[unconfined]\nfn main() {\n    println!("{}", %s(30));\n}\n' "$1" "$3" "$2" "$1"; }
deal(){ awk -v f="fn $1(" 'index($0,f)==1{on=1} on&&/^\{/{exit} on' "$F" | sed 's,//.*,,'; }
echo; echo "Lab 5: The five papers"; echo
R="A  The word fee"; A=0
word fee 'if amount < 100 { 1 } else { 0 }' 'result ≡ specs.fee amount' | try feeword "$W"; r=$?
if [ $r = 0 ]; then ok "$R"; A=1; elif [ $r = 2 ]; then broken "$R" feeword
else no "$R" "Your word says something else than the rule: under 100 it costs 1, from 100 on nothing."; fi
R="B  The five papers"; P=("" '(result ≡ 0) ⊎ (result ≡ 1)' '(amount < 100 → result ≡ 1) × (100 ≤ amount → result ≡ 0)' 'amount < 100 → result ≡ 1 × 100 ≤ amount → result ≡ 0' 'amount < 100 → result ≡ 1' '(amount < 100 × result ≡ 1) ⊎ (100 ≤ amount × result ≡ 0)')
B=1; for i in 1 2 3 4 5; do a=$(sed -n "s/^answer $i *= *//p" "$LAB/papers.txt" | tr -d ' \r' | tr 'A-Z' 'a-z'); m=""
  case $a in
    "") m="Paper $i has no answer yet.";;
    good) case $i in 2|5) ;; *) m="Paper $i: you say good. But a wrong bank gets through. Which number?";; esac;;
    *[!0-9]*) m="Paper $i: write good, or one number.";;
    *) if [ ${#a} -gt 18 ]; then m="Paper $i: please take a smaller number."; else word fee "$a" "${P[$i]}" | try "paper$i" "$HERE/Lib.antt" || m="Paper $i: the bank that always takes $a is refused. Try another number, or is this one good?"; fi;;
  esac; [ -n "$m" ] && { no "$R" "$m"; B=0; break; }; done
[ $B = 1 ] && ok "$R: 2 good ones, 3 empty ones"
R="C  The gift that was wrong"
word gift 'if amount < 1000 { 0 } else { 5 }' 'result ≡ specs.gift amount' | try giftword "$W"; r=$?
if [ $r = 2 ]; then broken "$R" giftword; elif [ $r = 1 ]; then no "$R" "Take 30, 1000 and 999, and work out the word gift by hand. Is it the rule?"
elif { sed -n '/^fn gift(/,/^}/p' "$F" | sed 's/^fn/#[total]\nfn/;s,//.*,,'; printf '\n#[unconfined]\nfn main() {\n    println!("{}", gift(30));\n}\n'; } | try giftcode "$W"; then ok "$R"
else no "$R" "The word is right now. But the code in main.rt still does the old thing."; fi
R="D  What Anna pays"; Q='fn main() {
    println!("ok");
}'
FEE='#[total]
fn fee(amount: u64) -> u64
    ensures { result ≡ specs.fee amount }
{
    if amount < 100 { 1 } else { 0 }
}'
payer(){ printf '%s\n\n' "$FEE"; deal pay; printf '{\n    let f = fee(amount);\n    *from -= %s;\n    *to += amount;\n    *bank += f;\n}\n\n#[unconfined]\n%s\n' "$1" "$Q"; }
if [ $A = 0 ]; then no "$R" "Do part A first."
elif ! word cost 'if amount < 1000 { if amount < 100 { amount + 1 } else { amount } } else { 0 }' 'amount < 1000 → result ≡ specs.cost amount' | try costword "$W"; then no "$R" "The word cost isn't right yet. For 30 it should be 31, and for 500 it should be 500."
else payer 'amount + f' | try paygood "$W"; r=$?
  if [ $r = 2 ]; then broken "$R" paygood; elif [ $r = 1 ]; then no "$R" "The honest bank is refused. Look at your ensures again: from.new, from.old and the cost."
  elif payer 'amount' | try payforgets "$W"; then no "$R" "A bad bank got through: it forgets the fee. Write one more ensures, for from."
  elif ! bazel build //lab5/bank > "$LAB/build.log" 2>&1; then no "$R" "The promise is right. But your whole bank doesn't build yet. Do part C first."
  else ok "$R"; fi; fi
echo; [ $N = 4 ] && echo "All 4 done. You can read a promise, and you can see when it's empty." || echo "$N of 4 done."
