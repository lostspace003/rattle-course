"""The checker for Lab 1. You don't need to change this file."""

def middle(low, high):
    return low + (high - low) // 2

PAIRS = [(low, high) for low in range(256) for high in range(low, 256)]   # every allowed pair: 32,896 of them
LISTS = [[], [1], [2, 1], [3, 1, 2], [5, 5, 1], [1, 2, 3], [9, 0, 9, 0]]

def first_break(promise, code):
    """The first pair where the code breaks the promise, or None if it always keeps it."""
    for low, high in PAIRS:
        if not promise(low, high, code(low, high)):
            return low, high
    return None

def is_real_middle(code):
    return all(code(low, high) == middle(low, high) for low, high in PAIRS)

def part_a(m):
    a, b = m.UGLY_PAIR
    if not all(isinstance(n, int) and 0 <= n <= 255 for n in (a, b)):
        return "Use two whole numbers from 0 to 255."
    got, want = m.middle_buggy(a, b), (a + b) // 2
    return None if got != want else f"{a} and {b} give {got}, which is right. Try bigger numbers."

def cheat(promise, code):
    if is_real_middle(code):
        return "This code finds the real middle. Be lazier."
    bad = first_break(promise, code)
    return None if bad is None else f"The promise is broken for low={bad[0]}, high={bad[1]}: your code returned {code(*bad)}."

def part_c(m):
    bad = first_break(m.promise_3, middle)
    if bad:
        return f"Your promise refuses the honest answer for low={bad[0]}, high={bad[1]}."
    lazy = [("return low", lambda l, h: l), ("return high", lambda l, h: h), ("always 0", lambda l, h: 0),
            ("one too big", lambda l, h: min(h, middle(l, h) + 1)), ("one too small", lambda l, h: max(l, middle(l, h) - 1)),
            ("wrong only for 200 and 254", lambda l, h: l if (l, h) == (200, 254) else middle(l, h))]
    for name, code in lazy:
        if first_break(m.promise_3, code) is None:
            return f"A lazy function still gets through: {name}."
    return None

def part_d1(m):
    if all(m.lazy_sort(list(x)) == sorted(x) for x in LISTS):
        return "This really sorts. Be lazier."
    for x in LISTS:
        if not m.sort_promise_weak(x, m.lazy_sort(list(x))):
            return f"The weak promise is broken for {x}."
    return None

def part_d2(m):
    for x in LISTS:
        if not m.sort_promise_strong(x, sorted(x)):
            return f"Your promise refuses the honest answer for {x}."
    lazy = [("return an empty list", lambda x: []), ("drop the repeats", lambda x: sorted(set(x))),
            ("same length, all zeros", lambda x: [0] * len(x)), ("return the list unchanged", lambda x: list(x)),
            ("right items, wrong count of each", lambda x: sorted(set(x)) + [max(x)] * (len(x) - len(set(x))) if x else [])]
    for name, code in lazy:
        if all(m.sort_promise_strong(x, code(x)) for x in LISTS):
            return f"A lazy sort still gets through: {name}."
    return None

def run(m):
    steps = [("A  Find the hidden bug", lambda: part_a(m)),
             ("B1 Cheat promise 1", lambda: cheat(m.promise_1, m.lazy_1)),
             ("B2 Cheat promise 2", lambda: cheat(m.promise_2, m.lazy_2)),
             ("C  A promise nobody can cheat", lambda: part_c(m)),
             ("D1 Cheat the sort promise", lambda: part_d1(m)),
             ("D2 Fix the sort promise", lambda: part_d2(m))]
    done = 0
    for name, step in steps:
        try:
            problem = step()
        except Exception as e:
            problem = f"Your code stopped with an error: {type(e).__name__}: {e}"
        done += problem is None
        print(("[DONE]  " if problem is None else "[TO DO] ") + name + ("" if problem is None else f"\n          {problem}"))
    print(f"\n{done} of {len(steps)} done." + (" You think like a promise writer now." if done == len(steps) else ""))
    return 0 if done == len(steps) else 1
