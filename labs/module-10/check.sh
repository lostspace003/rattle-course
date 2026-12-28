#!/usr/bin/env bash
# The checker for the final project. Run it as often as you like: bash check.sh
export PATH="$HOME/bin:$PATH"
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check.py"
