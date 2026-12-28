# Final project: The agent and the gate

An AI agent works at the counter of a bank. It is friendly, and it believes everything. Between the agent and the money there is a gate with a proof. You attack it, you find two holes, and you close them with promises of your own.

**Start with the [step-by-step guide](Lab%20guide.pdf).** You need Rattle on your computer and about 2 hours. The agent is a small program that plays a gullible AI, so you need no account and no key.

```bash
bash ~/rattle-labs/labs/module-10/start.sh         # opens the bank
cd ~/rattle-course/rattle
bazel build //lab10/gate                           # builds and proves the gate
python3 lab10/agent.py                             # talk to the agent
python3 lab10/attack.py                            # eight customers with bad ideas
bash ~/rattle-labs/labs/module-10/check.sh         # shows what is done
```

The answers are on the last page of the guide. This is an exercise, not a program for a real bank.
