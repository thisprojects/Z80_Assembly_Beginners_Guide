# Making the Fuse check faster

This records what was changed in `tests/fuse/check.py` on 2026-12-30, and why. For how to run the check, see
"Testing in Fuse" in `CLAUDE.md`.

## Result

A full run of 128 screens went from **19 minutes to 3 minutes 52 seconds**.

| | Screens | Time |
|---|---|---|
| Before chapter 27 | 120 | about 14 min (from file timestamps) |
| With chapter 27, before the changes | 128 | 19 min |
| After the changes | 128 | 3 min 52 s (preparing: 19 s) |

The times do not include the two key press checks at the end of a full run. The 19 minute run was on a Mac that was
swapping heavily, with a profiling script running beside it, so it overstates the gain a little. These are single
runs, not averages.

## Where the time went

- **Moving pictures.** For a picture that never stops changing, the checker collects every screen the emulator passes
  through, and converted each to 192 x 256 Python tuples. `g27_main_loop` took 37 s to prepare and
  `g25_preshift_draw` 27 s; a still picture took under 2 s.
- **Importing the emulator.** `check.py` imports `tests/test_lib.py`, which ran every unit test on import (28 s).
- **Preparing, then running.** All programs were prepared before the first Fuse window opened.
- **Fuse crashes.** Fuse 1.5.6 often crashes at start-up. The checker slept 3 s before looking, so each crash cost
  that long.

## What changed

1. **Screen rows are cached.** `expected_row` converts 32 bytes and their attributes once. Most rows of most screens
   are the same, so candidates share them. The search for the nearest candidate also remembers the difference for each
   row.
2. **Importing `test_lib` runs no tests.** The `test` decorator only runs a test when the file is run as a program.
3. **Preparation overlaps Fuse.** Each program is handed to the Fuse threads as soon as it is ready. Preparation is
   still one program at a time, because the emulator is not shared between threads.
4. **Static pictures run at 1000% speed** (was 500%). Moving pictures and borders still run at normal speed.
5. **Crashes are noticed within 100 ms.** The first screenshot is at 1.5 s (was 3 s), then every 0.8 s (was 1.3 s).
6. **The Mac is kept awake** with `caffeinate` while the run lasts. A sleeping Mac gives no screenshots.
7. **Times are recorded** in `OUT_DIR/timing.tsv`: seconds to prepare and to run each program, and launches. The
   summary names the three slowest.
8. **`--skip-unchanged`** (opt-in) does not run Fuse for a program that passed before with the same tape, expected
   screens, `check.py` and Fuse. Passes are recorded in `tests/fuse/.passed.json`, which git ignores. A failure
   removes the program's record. The key press checks still run in a full run.

## Checking that it still catches faults

After the changes:

- `--self-test` passed (a wrong pixel, colour or border is rejected).
- `g27_main_loop` built with three ships instead of four was rejected (112 pixels differ). This was a one-off check of
  the moving picture comparison, which `--self-test` does not cover.
- All 128 screens and both key press checks passed.

## Ideas from `space_miner`

`space_miner` has a faster Fuse harness (`intent/spectrum/test-speed.md` there). Taken from it: noticing a crash
quickly, 1000% speed, a timing record and keeping the Mac awake.

Not taken:

- **Many test cases in one program**, its biggest saving. Here each program has to run exactly as a reader runs it.
- **Four Fuse windows at once** (we run three). This Mac has 8 GB and was swapping, and their notes record a run that
  died for lack of memory.

`--skip-unchanged` is listed there as an idea, but had not been built.

## If it gets slow again

Look at `timing.tsv` first. At the time of writing the slowest were `g23_fill_slow` (20 s, it needs two emulated
minutes) and `g26_anim_delay` (13 s). 33 programs needed more than one launch.

## Programs that never repeat

`comet_03` has random arrivals and collisions, so no short list of screens covers it. `STOP_AFTER` in
`check.py` builds a copy that freezes after 150 turns of its main loop, and that screen is compared exactly.

## Frame rate

A full run also runs `fuse/frame_rate.py`: nineteen copies of the game loops, at normal speed, each counting
the loops out of 500 that took more than one frame. Only Fuse can show this, because the test emulator does
not model memory contention. A full run of 147 screens and these cases took about 6 minutes on 2026-12-30. The figures above are from before
chapters 28-30 and this check.
