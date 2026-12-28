#!/usr/bin/env bash
# The checker for Lab 9. Run it as often as you like: bash check.sh
KEYS="6a240c129d62 713dc29420c7 7b3654ec0920 b269c67ff9f0 232be0e01c22"
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab9
cd "$RATTLE" 2>/dev/null && [ -f "$LAB/report.txt" ] && [ -f "$LAB/promises.txt" ] || { echo "Run this first: bash start.sh"; exit 1; }
echo; echo "Lab 9: The inspector"; echo; echo "Part 1: five AIs"
G=0; set -- $KEYS
for x in a b c d e; do
  w=$(sed -nE "s/^ *$x *= *([A-Za-z]+).*/\1/p" "$LAB/report.txt" | head -1 | tr 'A-Z' 'a-z'); k=$1; shift
  if [ -z "$w" ]; then echo "[TO DO] AI $x   no word in your report yet"
  elif [[ ! $w =~ ^(honest|proof|condition|promise|dictionary)$ ]]; then echo "[TO DO] AI $x   \"$w\" is not one of the five words"
  elif [ "$(printf '%s' "rattle-lab9:$x:$w" | sha256sum | cut -c1-12)" = "$k" ]; then echo "[DONE]  AI $x   $w"; G=$((G+1))
  else echo "[TO DO] AI $x   not \"$w\". Look again: bash look.sh $x"; fi
done
echo; echo "Part 2: your promises for withdraw"
P=$(grep -vE '^ *(--|$)' "$LAB/promises.txt")
if ! grep -q ensures <<<"$P"; then echo "[TO DO] There is no promise in promises.txt yet."; echo; exit 0; fi
if grep -qE 'requires|proved|unproved|\{ *result *≡ *true' <<<"$P"; then echo "[TO DO] Only ensures lines, please. A requires is not allowed here."; exit 1; fi
B=('if amount <= balance { balance - amount } else { balance }' 'balance' 'if amount <= balance { balance - amount } else { 0 }' 'if amount < balance { balance - amount - 1 } else if amount == balance { 0 } else { balance }' 'if amount < balance { balance - amount } else { balance }')
T=("" "it never pays out anything" "not enough money? it empties the account" "it always takes one coin more" "you can't take out your last coin")
W=$LAB/withdraw; rm -rf "$W"; S=0; OKH=0
for i in 0 1 2 3 4; do
  D=$W/p$i; mkdir -p "$D/src" "$D/proofs"; cp "$HERE/ai/b/proofs/Lib.antt" "$D/proofs/"
  printf 'load("//bazel:rules.bzl", "rattle_library")\n\nrattle_library(\n    name = "p%s",\n    deps = ["//library/std"],\n)\n' $i > "$D/BUILD.bazel"
  printf '#[total]\npub fn withdraw(balance: u64, amount: u64) -> u64\n%s\n{\n    %s\n}\n' "$P" "${B[$i]}" > "$D/src/lib.rt"
  bazel build "//lab9/withdraw/p$i" > "$D/build.log" 2>&1; r=$?
  if [ $r != 0 ] && ! grep -q 'has goals that' "$D/build.log"; then echo "[TO DO] Rattle can't read your promises yet. Its first message:"; grep -m1 -A6 '^error' "$D/build.log" | cut -c1-130; echo; exit 1; fi
  if [ $i = 0 ]; then
    if [ $r = 0 ]; then echo "[DONE]  the honest program is accepted"; OKH=1
    else echo "[TO DO] the honest program is refused. You promise something that isn't always true."; echo "        Think of somebody who has 100 and wants 500."; echo; exit 0; fi
  elif [ $r = 0 ]; then echo "[TO DO] sneaky program $i slips through: ${T[$i]}"
  else echo "[DONE]  sneaky program $i is caught: ${T[$i]}"; S=$((S+1)); fi
done
echo; if [ $G = 5 ] && [ $S = 4 ]; then echo "All done. 5 of 5 AIs, 4 of 4 sneaky programs. You are the inspector now."; else echo "$G of 5 AIs, $S of 4 sneaky programs."; fi
