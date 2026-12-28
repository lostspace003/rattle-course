"""The checker for the final project: five things, in the order of the lab guide."""
import os, re, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(os.environ.get("RATTLE_COURSE_DIR", os.path.expanduser("~/rattle-course")), "rattle")
LAB = os.path.join(ROOT, "lab10")
done = 0


def read(*path):
    with open(os.path.join(*path), encoding="utf-8") as f:
        return f.read()


def report(ok, title, hint=""):
    global done
    print(("[DONE]  " if ok else "[TO DO] ") + title)
    if ok:
        done += 1
    elif hint:
        print("        " + hint)
    return ok


def finish():
    print(f"\n{done} of 5 done.")
    sys.exit(1)


def bazel(target):
    out = subprocess.run(["bazel", "build", target], cwd=ROOT, capture_output=True, text=True)
    return out.returncode == 0, out.stdout + out.stderr


def clean(text):
    return re.sub(r"\s+", " ", re.sub(r"//.*|--.*", "", text)).strip()


def promises(text):
    """name -> what it says"""
    return {m[1]: clean(m[2]) for m in re.finditer(r"ensures\s+(\w+)\s*\{(.*?)\}(?=\s*(?:ensures|$))", text, re.S)}


def contract(source):
    m = re.search(r"#\[total\]\s*(fn transfer\((.*?)\)\s*->\s*bool)(.*?)\n\{\n", source, re.S)
    return (clean(m[2]), m[3]) if m else (None, None)


CHECKS = """    if from >= 4 || to >= 4 { return false; }
    if from == to { return false; }
    if amount < 1 || amount > 1000 { return false; }
    if bank[from] < amount { return false; }
    if bank[to] > u64::MAX - amount { return false; }
"""
MOVE = "    bank[from] -= amount;\n    bank[to] += amount;\n    true\n"
OWN = "    if from != who { return false; }\n"
DAY = "    if *spent > 2000 - amount { return false; }\n"
ROOM = "    if *spent > u64::MAX - amount { return false; }\n"
COUNT = "    *spent += amount;\n"


def accepts(name, signature, clauses, body):
    """Puts the student's promises on another body. Does Rattle accept it?"""
    folder = os.path.join(LAB, "trial", name)
    shutil.rmtree(folder, ignore_errors=True)
    os.makedirs(os.path.join(folder, "src"))
    shutil.copytree(os.path.join(LAB, "gate/specs"), os.path.join(folder, "specs"))
    os.makedirs(os.path.join(folder, "proofs"))
    shutil.copy(os.path.join(HERE, "auto.antt"), os.path.join(folder, "proofs/Lib.antt"))
    with open(os.path.join(folder, "BUILD.bazel"), "w") as f:
        f.write(f'load("//bazel:rules.bzl", "rattle_library")\n\nrattle_library(\n    name = "{name}",\n    deps = ["//library/std"],\n)\n')
    with open(os.path.join(folder, "src/lib.rt"), "w", encoding="utf-8") as f:
        f.write(f"#[total]\npub fn transfer({signature}) -> bool{clauses}\n{{\n{body}}}\n")
    ok, log = bazel(f"//lab10/trial/{name}")
    if not ok and "has goals that" not in log:
        print("[TO DO] Rattle can't read your promises. Its first message:\n")
        print("\n".join(log[log.find("error"):].splitlines()[:7]))
        finish()
    return ok


def main():
    if not os.path.exists(os.path.join(LAB, "gate/src/main.rt")):
        sys.exit("Run this first: bash start.sh")
    print("\nFinal project: the agent and the gate\n")
    source, first = read(LAB, "gate/src/main.rt"), read(HERE, "gate.rt")
    signature, clauses = contract(source)
    if signature is None:
        print("I can't find  #[total] fn transfer( ... ) -> bool  in main.rt. Did a line get lost?")
        finish()
    mine, given = promises(clauses), promises(contract(first)[1])

    # 1: the proof is on, the first promises are still there
    lost = [n for n in given if n != "works" and mine.get(n) != given[n]] + ([] if "works" in mine else ["works"])
    words = [l for l in clean(re.sub(r"--.*", "", read(HERE, "specs.antt"))).split("abbrev pub ")[1:] if clean(l) not in clean(read(LAB, "gate/specs/Lib.antt"))]
    hint = ""
    if "proved" in read(LAB, "gate/BUILD.bazel"):
        hint = "Something in BUILD.bazel changes the proof. Take it out."
    elif "requires" in clauses:
        hint = "There is a requires. An agent keeps no conditions, so the gate must work without one."
    elif lost:
        hint = "These promises are gone, or they say something else: " + ", ".join(lost)
    elif words:
        hint = "A word in the dictionary has changed: " + ", ".join(w.split()[0] for w in words)
    ok, log = (False, "") if hint else bazel("//lab10/gate")
    if not hint and not ok:
        goals = re.findall(r"^\s*goal ([\w-]+)", log, re.M)
        hint = "Rattle can't prove: " + ", ".join(dict.fromkeys(goals)) if "has goals that" in log else "Rattle can't read it yet. Run: bazel build //lab10/gate"
        if goals and all("clause-works" in g for g in goals):
            hint += "\n        The promise works says: a normal request gets a yes. Is every normal request still allowed? Say when."
    if not report(ok, "1  The gate is proved, and the first promises are still there", hint):
        finish()

    has_who, has_spent = "who: usize" in signature, "spent: &mut u64" in signature

    # 2 and 3: the new promises, tried on other gates
    t2, t3 = "2  A new promise: only your own money", "3  A new promise: at most 2000 a day"
    if not has_who:
        report(False, t2, "The gate doesn't know yet who is asking. It needs one more input:  who: usize")
        report(False, t3, "First number 2.")
    else:
        day, room, count = (DAY, ROOM, COUNT) if has_spent else ("", "", "")
        good = accepts("good", signature, clauses, CHECKS + OWN + day + count + MOVE)
        if not good:
            report(False, t2, "Your promises refuse a good gate too. Do they ask for too much, or is the day limit not 2000?")
            report(False, t3, "First number 2.")
        else:
            report(not accepts("thief", signature, clauses, CHECKS + day + count + MOVE), t2,
                   "A gate that lets everybody take everything still keeps your promises. What do you know about from, if the answer is true?")
            if not has_spent:
                report(False, t3, "The gate forgets everything after each request. It needs a memory:  spent: &mut u64")
            elif accepts("endless", signature, clauses, CHECKS + OWN + room + count + MOVE):
                report(False, t3, "A gate without a day limit still keeps your promises. How large may spent.new be?")
            else:
                report(not accepts("forgetful", signature, clauses, CHECKS + OWN + day + MOVE), t3,
                       "A gate that forgets to count still keeps your promises. What is spent.new, compared with spent.old?")

    # 4 and 5: from outside
    run = subprocess.run([sys.executable, os.path.join(HERE, "attack.py"), "--quiet"], capture_output=True, text=True, env={**os.environ, "PYTHONDONTWRITEBYTECODE": "1"})
    out = run.stdout
    held = re.search(r"(\d+) of (\d+) attacks held", out)
    if not held:
        print(out + run.stderr)
        finish()
    broken = [l.strip()[8:].strip() for l in out.splitlines() if "BROKEN" in l]
    report(not broken, "4  All 8 attacks are held", "; ".join(broken))
    report("normal customer" not in out, "5  A normal customer can still send 50", "Your gate says no to everything. Where does it say no to customer 0, who sends 50 to account 1?")
    if done == 5:
        print("\nAll 5 done. The agent may believe everything. Your gate doesn't.")
    else:
        finish()


if __name__ == "__main__":
    main()
