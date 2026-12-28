#!/usr/bin/env bash
# Sets up Rattle for the Gennoor Tech course, with a ready-built compiler. Ubuntu 24.04 or 26.04, also inside WSL.
# Not an official Anthropic download. Rattle is a research preview: learn with it, do not ship with it.
set -euo pipefail
COMMIT=3237c1496bb7566637d2bacf51c67d8c984d4e56
PACK=rattle-course-3237c149-linux-x86_64
PACK_SHA=571bbf2b6efe598084a5624cdf3748cfcf8d970c021ca6382dbc09537419b571
PACK_URL=${PACK_URL:-https://github.com/lostspace003/rattle-course/releases/download/v1.0/$PACK.tar.xz}
BAZEL_SHA=37c6c243a5a0d2cb6a16a74012c108c47ae9eb5c0455251881e66e7f393a4ce1
DIR=${RATTLE_COURSE_DIR:-$HOME/rattle-course}
say(){ printf '\n\033[1m%s\033[0m\n' "$*"; }
stop(){ printf '\n\033[1;31mSTOP: %s\033[0m\n' "$*"; exit 1; }

say "1/5 Checking this computer"
[ "$(uname -s)-$(uname -m)" = Linux-x86_64 ] || stop "Rattle needs 64-bit Intel or AMD Linux (or WSL on Windows)."
[ "$(id -u)" != 0 ] || stop "Run this as your normal user, not as root."
grep -qw avx2 /proc/cpuinfo || stop "This processor has no AVX2, which Rattle needs."
MEM=$(awk '/MemTotal/{print int($2/1048576+0.5)}' /proc/meminfo); FREE=$(df -Pk "$HOME" | awk 'NR==2{print int($4/1048576)}')
echo "Memory: $MEM GB. Free disk: $FREE GB."
[ "$FREE" -ge 12 ] || stop "Please free at least 12 GB of disk space."
[ "$MEM" -ge 11 ] || echo "WARNING: less than 12 GB of memory is available here. In WSL, raise it in .wslconfig (see the setup guide)."

say "2/5 Installing gcc, git and curl (asks for your Linux password)"
need=(); for p in gcc g++ git curl xz-utils ca-certificates; do dpkg -s "$p" >/dev/null 2>&1 || need+=("$p"); done
if [ ${#need[@]} -gt 0 ]; then sudo apt-get update -qq; sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${need[@]}" >/dev/null; fi; echo ok

say "3/5 Installing Bazel, the build tool"
mkdir -p "$HOME/bin"
if ! echo "$BAZEL_SHA  $HOME/bin/bazel" | sha256sum -c --status - 2>/dev/null; then
  [ ! -e "$HOME/bin/bazel" ] || stop "$HOME/bin/bazel already exists and is a different version. Move it away, then run this again."
  curl -fsSL -o "$HOME/bin/bazel.part" https://github.com/bazelbuild/bazelisk/releases/download/v1.31.0/bazelisk-linux-amd64
  echo "$BAZEL_SHA  $HOME/bin/bazel.part" | sha256sum -c --quiet -; chmod +x "$HOME/bin/bazel.part"; mv "$HOME/bin/bazel.part" "$HOME/bin/bazel"
fi; echo ok

say "4/5 Getting Rattle from Anthropic's GitHub, at the version this course uses"
mkdir -p "$DIR"; cd "$DIR"
[ -d .git ] || git init -q .
git remote get-url origin >/dev/null 2>&1 || git remote add origin https://github.com/anthropics/rattle.git
[ "$(git rev-parse -q --verify HEAD || true)" = "$COMMIT" ] || { git fetch -q --depth 1 origin "$COMMIT"; git -c advice.detachedHead=false checkout -q "$COMMIT"; }; echo ok

say "5/5 Adding the ready-built compiler"
if [ ! -x rattle/build/rattle ]; then
  T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  curl -fsSL -o "$T/p.tar.xz" "$PACK_URL"; echo "$PACK_SHA  $T/p.tar.xz" | sha256sum -c --quiet - || stop "The download is damaged. Run this again."
  tar -C "$T" -xf "$T/p.tar.xz"; mkdir -p rattle/build; cp "$T/$PACK/rattle" rattle/build/rattle
fi; echo ok
grep -qs 'HOME/bin' "$HOME/.bashrc" || echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"

say "Ready. Now prove and run your first program (the first time takes 5 to 20 minutes):"
echo "  source ~/.bashrc"
echo "  cd $DIR/rattle"
echo "  echo hello | bazel run //tests/programs/cat"
