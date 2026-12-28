#!/usr/bin/env bash
# The checker for Lab 3. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
RATTLE=${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle; LAB=$RATTLE/lab3; F=$LAB/bank/src/main.rt
cd "$RATTLE" 2>/dev/null && [ -f "$F" ] || { echo "Run this first: bash start.sh"; exit 1; }
N=0; ok(){ echo "[DONE]  $1"; N=$((N+1)); }; no(){ echo "[TO DO] $1"; echo "        $2"; }
has(){ grep -v '^ *//' "$F" | grep -Eq "$1"; }
echo; echo "Lab 3: Find the missing money"; echo
has 'fn show\( *[a-z_]+ *: *&Account *\)' && ok "A  show only looks" || no "A  Let show borrow the account" "It may look at the account, but not keep it."
has 'fn deposit\( *[a-z_]+ *: *&mut Account *,' && ok "B  deposit may change the account" || no "B  Let deposit change the account" "It adds money, so looking is not enough."
grep -v '^ *//' "$F" | awk '/^fn main\(\)/{m=1} m' | grep -q 'Problem::NoSuchAccount' && ok "C  Every case has an answer" || no "C  Add the missing case" "What should the bank say when the account does not exist?"
if ! bazel build //lab3/bank >"$LAB/build.log" 2>&1; then
  no "D  Find the missing money" "First the bank has to build. The first message:"; grep -m1 -A4 '^error' "$LAB/build.log" | cut -c1-110 | sed 's/^/        /'
else
  # your bank, with our own test instead of main
  mkdir -p "$LAB/test/src"; sed 's/name = "bank"/name = "test"/' "$LAB/bank/BUILD.bazel" > "$LAB/test/BUILD.bazel"
  { awk '/^fn main\(\)/{exit} 1' "$F"; cat "$HERE/test_main.txt"; } > "$LAB/test/src/main.rt"
  OUT=$(bazel run //lab3/test 2>"$LAB/test.log" | tail -1)
  case "$OUT" in "all fine") ok "D  No money disappears any more";; "") no "D  Find the missing money" "The test could not run. Look in lab3/test.log";; *) no "D  Find the missing money" "$OUT";; esac
fi
echo; [ $N = 4 ] && echo "All 4 done. The bank is open." || echo "$N of 4 done."
