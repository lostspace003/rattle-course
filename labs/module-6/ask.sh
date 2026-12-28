#!/usr/bin/env bash
# Shows what Rattle still asks you, without the lines from the build tool.
#   bash ask.sh           everything
#   bash ask.sh larger    only what is about larger
export PATH="$HOME/bin:$PATH"; cd "${RATTLE_COURSE_DIR:-$HOME/rattle-course}/rattle" || exit 1
[ -d lab6/bank ] || { echo "Run this first: bash start.sh"; exit 1; }
if bazel build //lab6/bank > lab6/build.log 2>&1; then echo "Rattle has no more questions."; exit 0; fi
python3 - lab6/build.log "${1:-}" <<'PY'
import re,sys
t=open(sys.argv[1],encoding="utf8",errors="replace").read();w=sys.argv[2]
i=t.find("\nerror");t=t[i+1:] if i>=0 else t
parts=re.split(r"\n\n(?=error)",t)
def name(n):
    n=re.sub(r"^known\.","",n)
    if n.startswith("args."):return n[5:]
    if n.endswith(".result"):return "new "+n[:-7]
    if n.startswith("loop-"):return n.split(".",1)[-1]
    if n.startswith("if-"):return "new "+n.split(".")[-1]
    return n
def numbers(block):
    out=[]
    text=" ".join(re.sub(r"^\s*(--)?\s*","",l) for l in block)
    for a,b,c in re.findall(r"`Prim\.Native\.Nat\.◌/◌ known\.([\w.\-]+) (\d+)` *= *`(\d+)`",text):out.append(f"{name(a)} / {b} = {c}")
    for a,b in re.findall(r"`known\.([\w.\-!]+)` *= *`(\d+)`",text):
        s=name(a)+" = "+b
        if s not in out:out.append(s)
    return out
for p in parts:
    if not p.startswith("error") or (w and w not in p):continue
    L=[l for l in p.split("\n") if not re.match(r"^(INFO|ERROR|Use --|Target|found |rattle)",l)];k=0
    while k<len(L):
        l=L[k];j=k+1
        if re.match(r"^\s*--",l):
            while j<len(L) and re.match(r"^\s*--",L[j]):j+=1
        for x in L[k:j]:print(x if len(x)<=150 else x[:147]+"...")
        if j-k>1 or "--" in l[:10] or "the goal fails" in l:
            n=numbers(L[k:j])
            if n:print("      >>> Rattle's numbers:  "+",  ".join(n))
        k=j
    print()
PY
