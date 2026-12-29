#!/bin/zsh
# Run lib/ programs in the real Fuse emulator and screenshot each one.
# See "Testing in Fuse" in CLAUDE.md.
#
#   tests/fuse/run_fuse.sh [OUT_DIR] [program.asm ...]
#
# OUT_DIR   where taps/ and shots/ go (default: /tmp-style dir printed at the start;
#           pass a scratch directory, not the repo)
# programs  file names inside lib/, or paths relative to it (default: every lib/*.asm except the
#           routine-only files). Names starting gNN_ run on a 128K, the rest on a 48K.
# env WAIT  seconds to let each program load and run before the screenshot (default 9)
# env TRIES launch attempts per program (default 4); Fuse 1.5.6 sometimes crashes at start-up
HERE=${0:A:h}
ROOT=${HERE:h:h}
OUT=${1:-${TMPDIR:-/tmp}/fuse_check}; shift 2>/dev/null
FUSE=${FUSE:-/Applications/Fuse.app/Contents/MacOS/Fuse}
mkdir -p $OUT/taps $OUT/shots
[[ -x $OUT/winid ]] || swiftc -O $HERE/winid.swift -o $OUT/winid || exit 1
cd $ROOT/lib
# routine-only files: no entry point of their own, nothing to run
skip=" debug_output divide assert_a_equals fatal debug_hex ship_data "
for f in ${@:-*.asm}; do
  n=${f:t:r}
  [[ "$skip" == *" $n "* ]] && continue
  pasmo --tapbas ${f%.asm}.asm $OUT/taps/$n.tap 2>$OUT/taps/$n.err || { echo "$n: PASMO FAIL"; continue; }
  ok=0
  machine=48; [[ $n == g[0-9][0-9]_* ]] && machine=128
  for try in $(seq 1 ${TRIES:-4}); do
    $FUSE --machine $machine --no-sound --tape $OUT/taps/$n.tap >/dev/null 2>&1 &
    pid=$!
    sleep ${WAIT:-9}
    if kill -0 $pid 2>/dev/null; then
      id=$($OUT/winid $pid)
      if [[ -n "$id" ]]; then screencapture -x -o -l $id $OUT/shots/$n.png; ok=1; fi
    fi
    kill $pid 2>/dev/null; wait $pid 2>/dev/null
    [[ $ok == 1 ]] && break
  done
  [[ $ok == 1 ]] && echo "$n: shot (try $try)" || echo "$n: FAILED after ${TRIES:-4} tries"
done
echo "screenshots in $OUT/shots"
