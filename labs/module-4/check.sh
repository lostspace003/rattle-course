#!/usr/bin/env bash
# The checker for Lab 4. It puts your promise in front of good and bad banks. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab4; F=$LAB/bank/src/main.rt
cd "$RATTLE" 2>/dev/null && [ -f "$F" ] || { echo "Run this first: bash start.sh"; exit 1; }
N=0; ok(){ echo "[DONE]  $1"; N=$((N+1)); }; no(){ echo "[TO DO] $1"; echo "        $2"; }
# the lines from "fn NAME(" up to the opening brace: the name and your promise, without comments
deal(){ awk -v f="fn $1(" 'index($0,f)==1{on=1} on&&/^\{/{exit} on' "$F" | sed 's,//.*,,'; }
# try NAME PROMISE-OF BODY MAIN : does this bank pass?
try(){ d=$LAB/try/$1; mkdir -p "$d/src" "$d/proofs"; cp "$HERE/auto.antt" "$d/proofs/Lib.antt"; sed "s/name = \"bank\"/name = \"$1\"/" "$LAB/bank/BUILD.bazel" > "$d/BUILD.bazel"
  { deal "$2"; printf '{\n%s\n}\n\n#[unconfined]\nfn main() {\n%s\n}\n' "$3" "$4"; } > "$d/src/main.rt"
  bazel build "//lab4/try/$1" > "$LAB/try/$1.log" 2>&1 && return 0
  grep -q "that its tactic doesn't prove\|goals that proofs/" "$LAB/try/$1.log" && return 1; return 2; }
broken(){ no "$1" "This doesn't build. The first message:"; grep -m1 -A4 '^error' "$LAB/try/$2.log" | cut -c1-110 | sed 's/^/        /'; }
T='    *from -= amount;
    *to += amount;'; Q='    println!("ok");'
# three normal transfers, each with its own fresh accounts
C='    let (mut a, mut b): (u64, u64) = (100, 50);
    transfer(&mut a, &mut b, 30);
    let (mut c, mut d): (u64, u64) = (100, 50);
    transfer(&mut c, &mut d, 100);
    let (mut e, mut f): (u64, u64) = (100, 50);
    transfer(&mut e, &mut f, 0);'
echo; echo "Lab 4: Catch the bad banks"; echo
mkdir -p "$LAB/try"; A=0; HAS=$(deal transfer | grep -c ensures)
try good transfer "$T" "$Q"; r=$?
if [ $r = 2 ]; then broken "A  What must be true before" good
elif [ $r = 1 ] && [ "$(deal transfer | grep -c requires)" -lt 2 ]; then no "A  What must be true before" "Rattle can still find a case that goes wrong. You need two rules."
elif [ $r = 1 ]; then no "A  What must be true before" "The honest bank is refused. A rule is missing, or your ensures asks too much."
elif try callers transfer "$T" "$C"; then ok "A  Two fair rules before a transfer"; A=1
else no "A  What must be true before" "Your rules are too strict. A normal transfer of 30 is not allowed any more."; fi
if [ $A = 0 ] || [ "$HAS" = 0 ]; then no "B  What is true afterwards" "Write at least one ensures for transfer. Do part A first."
elif try loses transfer '    *from -= amount;' "$Q"; then no "B  What is true afterwards" "Bad bank 1 got through: it takes the money from Anna, and Ben gets nothing."
elif try sleeps transfer '' "$Q"; then no "B  What is true afterwards" "Bad bank 2 got through: it does nothing at all."
else ok "B  Bad banks 1 and 2 are caught"; fi
Y='    if *from < amount {
        return false;
    }
    *from -= amount;
    *to += amount;
    true'
W='    if *from < amount {
        *from = 0;
        return false;
    }
    *from -= amount;
    *to += amount;
    true'
Z='    if *from < amount {
        return false;
    }
    true'
R="C  A yes and a no you can trust"
if [ "$(deal try_transfer | grep -c ensures)" = 0 ]; then no "$R" "Write ensures for try_transfer. Start with: result ≡ true → ..."
else try polite try_transfer "$Y" "$Q"; r=$?
  if [ $r = 2 ]; then broken "$R" polite
  elif [ $r = 1 ]; then no "$R" "The honest bank is refused. Your promise asks for something that isn't true."
  elif try takes try_transfer "$W" "$Q"; then no "$R" "Bad bank 3 got through: it says no, and takes the money anyway."
  elif try pretends try_transfer "$Z" "$Q"; then no "$R" "A bad bank got through: it says yes, and moves nothing."
  elif try refuses try_transfer '    false' "$Q"; then no "$R" "Bad bank 4 got through: it always says no."
  else ok "C  Bad banks 3 and 4 are caught"; fi; fi
if ! bazel build //lab4/bank > "$LAB/build.log" 2>&1; then no "D  The customer who types 500" "Your bank doesn't build yet. Do the other parts first, then look at main."
elif [ "$(bazel run //lab4/bank 2>/dev/null | tail -1)" = "Anna 70, Ben 80" ] && sed -n '/^fn main/,$p' "$F" | grep -v '^ *//' | grep -Eq 'try_transfer\(.*typed'; then ok "D  The customer gets a polite no"
else no "D  The customer who types 500" "Use try_transfer for what the customer typed. At the end: Anna 70, Ben 80."; fi
echo; [ $N = 4 ] && echo "All 4 done. No bad bank gets past your promises." || echo "$N of 4 done."
