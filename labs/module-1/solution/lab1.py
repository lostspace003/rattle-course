"""Lab 1: Be the lazy one.          Run it:  python lab1.py
Rattle course, Module 1. Needs only Python 3.8 or newer.

This is the SOLUTION. Try the lab yourself first.
"""

# ---------- Part A: find the hidden bug ----------
# One byte holds 0 to 255. Anything bigger wraps around, like a full glass.
def byte(n):
    return n % 256

def middle_buggy(a, b):
    return byte(a + b) // 2

# YOUR TURN: choose two numbers from 0 to 255 that make middle_buggy WRONG.
UGLY_PAIR = (200, 100)


# ---------- Part B: cheat the weak promises ----------
# Each promise looks at low, high and result, and says True (kept) or False (broken).
def promise_1(low, high, result):
    return result <= high

def promise_2(low, high, result):
    return low <= result and result <= high

# YOUR TURN: write LAZY code that keeps the promise but does NOT find the middle.
def lazy_1(low, high):
    return 0

def lazy_2(low, high):
    return low


# ---------- Part C: write a promise nobody can cheat ----------
# YOUR TURN: make this promise accept the real middle and refuse every lazy function.
def promise_3(low, high, result):
    return result == (low + high) // 2


# ---------- Part D: one more, without numbers ----------
# This promise for a sort function is weak. It only asks for order.
def sort_promise_weak(before, after):
    return all(after[i] <= after[i + 1] for i in range(len(after) - 1))

# YOUR TURN: keep the weak promise without sorting anything.
def lazy_sort(items):
    return []

# YOUR TURN: in order AND nothing lost.
def sort_promise_strong(before, after):
    same_items = all(before.count(x) == after.count(x) for x in before + after)
    return same_items and sort_promise_weak(before, after)


if __name__ == "__main__":
    import sys, check
    sys.exit(check.run(sys.modules[__name__]))
