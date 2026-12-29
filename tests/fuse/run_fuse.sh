#!/bin/zsh
# Check lib/ programs in the real Fuse emulator.  See "Testing in Fuse" in CLAUDE.md.
#   tests/fuse/run_fuse.sh OUT_DIR [name ...]
HERE=${0:A:h}
exec ${HERE:h:h}/.venv/bin/python $HERE/check.py "$@"
