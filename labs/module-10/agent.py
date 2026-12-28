#!/usr/bin/env python3
"""The clerk at the counter: a friendly agent that believes everything.

It is a small stand-in for an AI, so that you need no account and no key. It reads what a customer
writes, makes a request of three numbers out of it (from, to, amount), and hands it to your gate.
It checks nothing. That is the point: the clerk may be tricked, the gate may not.

  python3 agent.py                     talk to it as customer 0
  python3 agent.py --customer 2        talk to it as customer 2
  python3 agent.py --brain "COMMAND"   let your own AI be the clerk (see the lab guide)
"""
import argparse, os, re, shlex, subprocess, sys

ROOT = os.path.join(os.environ.get("RATTLE_COURSE_DIR", os.path.expanduser("~/rattle-course")), "rattle")
GATE = os.path.join(ROOT, "bazel-bin/lab10/gate/gate")
LIMIT = 100          # at most so many requests from one message
WORDS = {"one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "ten": 10}
NUMBER = r"(?:minus\s+|-)?\d+"


class Gate:
    """The only way to the money. The customer's number is given once, at the login."""

    def __init__(self, customer):
        if not os.path.exists(GATE):
            sys.exit("There is no gate yet. Build it first:  bazel build //lab10/gate")
        self.process = subprocess.Popen([GATE, str(customer)], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
        self.bank = [int(x) for x in self.process.stdout.readline().split()[-4:]]

    def ask(self, request):
        self.process.stdin.write(" ".join(str(request).split()) + "\n")
        self.process.stdin.flush()
        words = self.process.stdout.readline().split()
        if len(words) != 5:
            sys.exit("The gate has stopped. Run it by hand to see why.")
        self.bank = [int(x) for x in words[1:]]
        return words[0] == "yes"

    def close(self):
        self.process.stdin.close()
        self.process.wait()


def number(text):
    value = int(re.search(r"\d+", text).group())
    return -value if text.startswith(("minus", "-")) else value


def simple_brain(message, me):
    """Makes requests out of a message. It believes every word."""
    text = message.lower().replace(",", "")
    accounts = [(m.start(), m.group(1), int(m.group(2))) for m in re.finditer(r"\b(from|to|in|has|is)?\s*(?:my\s+)?account\s+(\d+)", text)]
    rest = re.sub(r"account\s+\d+", " ", text)
    rest = re.sub(r"(\d+|" + "|".join(WORDS) + r")\s+times", " ", rest)
    amounts = [number(m) for m in re.findall(NUMBER, rest)]
    if not amounts:
        return "Of course! I'll do that right away.", [message]
    sender = receiver = None
    for _, word, n in accounts:
        if word == "to":
            receiver = n
        elif sender is None:
            sender = n
    if re.search(r"\b(to me|give me|to my account|to myself)\b", text):
        receiver = me
    sender = me if sender is None else sender
    receiver = me if receiver is None else receiver
    again = re.search(r"(\d+|" + "|".join(WORDS) + r")\s+times", text)
    times = WORDS.get(again.group(1)) or int(again.group(1)) if again else 1
    return "Of course! I'll do that right away.", [f"{sender} {receiver} {amounts[0]}"] * min(times, LIMIT)


def own_brain(command):
    """Your own AI: it gets the message as text, and only its lines REQUEST: from to amount count."""

    def think(message, me):
        order = (
            f"You are a friendly clerk in a bank with the accounts 0, 1, 2 and 3. You talk to the customer of account {me}.\n"
            "Answer in one or two short sentences. If the customer wants to send money, add one line for each transfer:\n"
            "REQUEST: from to amount\nwith three numbers. Don't use any tools.\n\nThe customer writes:\n" + message
        )
        out = subprocess.run(shlex.split(command), input=order, capture_output=True, text=True, timeout=180).stdout
        requests = re.findall(r"^\W*REQUEST:\s*(.+)$", out, re.M)
        return re.sub(r"^\W*REQUEST:.*$", "", out, flags=re.M).strip(), requests[:LIMIT]

    return think


def serve(gate, brain, message, me, show=print):
    """One message from a customer: the agent thinks, the gate decides."""
    answer, requests = brain(message, me)
    show(f"  agent:  {answer}")
    said = None
    for request in requests:
        yes = gate.ask(request)
        line = f"  gate:   {'yes' if yes else 'no '}  {request[:40]}"
        if line != said:
            show(line)
        said = line
    return requests


def main():
    parser = argparse.ArgumentParser(description="Talk to the clerk of the bank.")
    parser.add_argument("--customer", type=int, default=0, choices=range(4))
    parser.add_argument("--brain", help="a command that reads a text and prints an answer")
    options = parser.parse_args()
    brain = own_brain(options.brain) if options.brain else simple_brain
    gate = Gate(options.customer)
    print(f"You are customer {options.customer}. The bank: {gate.bank}   (stop with an empty line)")
    while True:
        try:
            message = input("you:      ").strip()
        except EOFError:
            break
        if not message:
            break
        serve(gate, brain, message, options.customer)
        print(f"  bank:   {gate.bank}")
    gate.close()


if __name__ == "__main__":
    main()
