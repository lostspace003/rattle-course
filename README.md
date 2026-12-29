# Rattle course by Gennoor Tech: labs and ready-built compiler

AI writes the code. You learn to make it **prove** the code is right.

Building the Rattle compiler yourself takes hours and a lot of memory. This download lets you skip that step.

## Please read first
- **Rattle is a research preview from Anthropic. Learn with it. Do not use it for real products.**
- This is **not** an official Anthropic download and not an official Anthropic course. Gennoor Tech built the compiler from Anthropic's public source, without changes.
- Source: https://github.com/anthropics/rattle at commit `3237c1496bb7566637d2bacf51c67d8c984d4e56`. Licence: Apache 2.0. All licence texts are inside the download.

## What your computer needs
| | |
|---|---|
| Processor | 64-bit Intel or AMD with AVX2. Not Apple M-series or other ARM chips |
| Memory | 16 GB (Rattle itself was tested with 12 GB) |
| Free disk | 12 GB |
| System | Ubuntu 24.04, or Windows with WSL 2 |

**No such computer?** You can still follow the course. Lab 1 needs only Python.

## Set up
On Windows, follow the [setup guide with pictures](Setup%20guide.pdf). It takes you from an empty computer to your first proved program. The short version is [SETUP-WINDOWS.md](SETUP-WINDOWS.md). On Ubuntu, run these lines:

```bash
curl -fsSLO https://raw.githubusercontent.com/lostspace003/rattle-course/v1.0/install.sh
less install.sh      # look at what it does, press q to leave
bash install.sh
```

Then prove and run your first program:

```bash
source ~/.bashrc
cd ~/rattle-course/rattle
echo hello | bazel run //tests/programs/cat
```

The last line should say `hello`. In our test (12 GB of memory, 8 processor threads) the setup took about 2 minutes and the first program about 6. Yours can take longer.

## Labs
| Module | Lab | Needs |
|---|---|---|
| Start | Lab 0: Install everything, with a [step-by-step guide](Setup%20guide.pdf) | Windows 11 |
| 1 | [Be the lazy one](labs/module-1), with a [step-by-step guide](labs/module-1/Lab%20guide.pdf) | Python 3.8 or newer |
| 2 | [Break the messenger](labs/module-2), with a [step-by-step guide](labs/module-2/Lab%20guide.pdf) | Rattle |
| 3 | [Find the missing money](labs/module-3), with a [step-by-step guide](labs/module-3/Lab%20guide.pdf) | Rattle |
| 4 | [Catch the bad banks](labs/module-4), with a [step-by-step guide](labs/module-4/Lab%20guide.pdf) | Rattle |
| 5 | [The five papers](labs/module-5), with a [step-by-step guide](labs/module-5/Lab%20guide.pdf) | Rattle |
| 6 | [Answer the detective](labs/module-6), with a [step-by-step guide](labs/module-6/Lab%20guide.pdf) | Rattle |
| 7 | [Five holes in the bank](labs/module-7), with a [step-by-step guide](labs/module-7/Lab%20guide.pdf) | Rattle |
| 8 | [Three loops](labs/module-8), with a [step-by-step guide](labs/module-8/Lab%20guide.pdf) | Rattle |
| 9 | [The inspector](labs/module-9), with a [step-by-step guide](labs/module-9/Lab%20guide.pdf) | Rattle |
| 10 | [Final project: The agent and the gate](labs/module-10), with a [step-by-step guide](labs/module-10/Lab%20guide.pdf) | Rattle, Python 3 |

Stuck? See [COMMON-PROBLEMS.md](COMMON-PROBLEMS.md).

## Rights
Rattle and its compiler: Copyright 2026 Anthropic PBC, Apache License 2.0, see [compiler/LICENSE](compiler/LICENSE) and [compiler/NOTICE](compiler/NOTICE). Labs, guides and setup script: Copyright 2026 Gennoor Tech, for your own learning.
