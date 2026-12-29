# Z80 Assembly Beginner's Guide

A book (`z80_book.html`) that teaches Z80 assembly on the ZX Spectrum, plus the code it uses.

- The zx-editor (the sibling `zx-editor` repo, which makes the book's graphics and music) is online at https://zx-editor.vercel.app/. Point readers there, not at a local server.
- `z80_book.html`: the book. Code listings are `<pre><code>` blocks with syntax-highlight `<span>`s.
- `lib/*.asm`: a complete, runnable version of every program in the book (the book's intro says so). Files with no `ORG`/entry point of their own (`debug_output`, `divide`, `assert_a_equals`, `fatal`, `debug_hex`) are routine listings that other programs `INCLUDE`. `ship_data.asm` is a zx-editor UDG export ("data only"), included by `g19_zxe_udg`; do not edit it by hand.
- `examples/`: early example files.
- `tests/test_lib.py`: automated tests (emulated Z80 + real Spectrum ROM). See `tests/README.md`.
- `tests/fuse/`: the Fuse check described below.
- `tools/` is gitignored (it holds the `rgbds` binaries). Do not put project scripts there.
- Throwaway files (taps, screenshots, scratch scripts) go in the scratchpad or another scratch directory, never in the repo.

## Git

**Never commit or push anything.** The user makes all commits. Leave changes in the working tree, in this repo and in `zx-editor`.

**Do not create branches.** Do all of the work on `main`, in this repo and in `zx-editor`.

## Conventions for code examples

- Chapters 1-16 target the ZX Spectrum 48K. The graphics and games section (`intent/graphics-and-games.md`, programs named `gNN_name.asm`) targets the **128K**. The `gNN_` prefix is what makes both test layers use a 128K, so use it for every program in that section and nowhere else.
- Everything is assembled with **pasmo** (`sjasmplus` is only a cross-check in the tests).
- In 128K programs: code and stack stay below `$C000` (the test limit is 16K from `0x8000`); when writing port `$7FFD`, keep `BANKM` (`$5B5C`) in step and never set bit 5; do not page bank 5 or 2 in at `$C000` (the test emulator reports it as a fault).
- In chapters 1-16, a complete program starts with `ORG 0x8000`, calls `CALL debug_init` before printing anything, ends with `INCLUDE "debug_output.asm"` and then `END 0x8000`. `END <address>` is what makes `pasmo --tapbas` build a loader that runs the code. Without it the code loads but never runs.
- `gNN_` programs also use `ORG 0x8000` and `END 0x8000`, but not `debug_output.asm`: they draw on the screen themselves. See the rules in `intent/graphics-and-games.md`.
- A listing in the book that has both `ORG` and `END` must match its `lib/` file line for line (comments and whitespace aside). A program the book shows in several pieces (e.g. `string_tools`: the first piece has `ORG`, the last has `END`) is one `lib/` file made of all the pieces in order.
- When you add a runnable example: put the complete file in `lib/`, make the book listing match it, add its name to `PROGRAMS` in `tests/test_lib.py` with a test that checks its screen output, then run both test layers below.

## Two layers of testing

1. **Automated** (fast, no GUI): `.venv/bin/python tests/test_lib.py` (or `... test_lib.py name1 name2` for some). Needs `pasmo`, `sjasmplus`, the Python `z80` package in `.venv`, and a 48K ROM (found inside Fuse.app, or set `Z80_ROM=/path/to/48.rom`). `g*` programs also need the two 128K ROMs, looked for beside the 48K one (or set `Z80_ROM128_0` and `Z80_ROM128_1`). Do not `pip install` anything into the venv or elsewhere to make something work; if a package is missing, say so and let the user decide. Note that most tests assemble with plain `pasmo` (a raw binary loaded straight at 0x8000), not `--tapbas`, so this layer does not exercise the BASIC loader or the `END` entry point.
2. **Fuse** (slow, real emulator, covers the `--tapbas` path): described next. Run it after adding or changing any `lib/` program, and before saying all the programs work.

## Testing in Fuse

Fuse runs fine from the command line on this Mac (Fuse 1.5.6, macOS 13, `/Applications/Fuse.app/Contents/MacOS/Fuse`). Do not say it cannot be run; do not wait for computer-use tools. The whole check is a shell script plus screenshots.

### Run it

```sh
tests/fuse/run_fuse.sh /path/to/scratch_dir              # every program in lib/ (about 10 s each, about 12 min in all)
tests/fuse/run_fuse.sh /path/to/scratch_dir loops.asm first.asm   # just some
WAIT=7 TRIES=4 tests/fuse/run_fuse.sh /path/to/scratch_dir        # tune the delay / retries
```

Run the full set in the background (it takes longer than a foreground command may run) and wait for the completion notice rather than polling. Do not run two copies at once.

For each program the script does this, in order:

1. `pasmo --tapbas lib/<name>.asm <out>/taps/<name>.tap`, run from inside `lib/` so `INCLUDE "debug_output.asm"` is found. Assembly errors are printed as `PASMO FAIL` and written to `<out>/taps/<name>.err`.
2. Starts Fuse: `Fuse --machine 48` (`128` for `g*` programs) `--no-sound --tape <name>.tap`. Fuse auto-loads a tape given with `--tape` (the loader types `LOAD ""` and runs it) so nothing else is needed. **Do not add `--auto-load`: this build rejects it** (`unrecognized option`). `--help` prints nothing on this build, so do not use it to look up options.
3. Waits `WAIT` seconds (default 9) for the tape to load and the program to run.
4. Finds Fuse's window with `tests/fuse/winid.swift` (compiled to `<out>/winid` on first use with `swiftc`; it needs no packages). It takes the process id and prints the window number.
5. `screencapture -x -o -l <window id> <out>/shots/<name>.png` captures just Fuse's window, even if other windows cover it. (A full-screen `screencapture` is cluttered and useless.) The window title bar is included, with a `Fuse - NNN%` title whose percentage varies; ignore it.
6. Kills the Fuse process it started, by pid. **Only stop Fuse processes you started yourself**; do not `pkill Fuse` unless you started every one running.
7. If Fuse died or no window appeared, repeats from step 2, up to `TRIES` (default 4) times. The output line says which try worked, e.g. `ascii_digit: shot (try 2)`, or `FAILED after 4 tries`.

Programs skipped by the script, because they have no entry point of their own: `debug_output`, `divide`, `assert_a_equals`, `fatal`, `debug_hex`, `ship_data`.

### 128K programs

`tests/g00_probe128.asm` checks the 128K tooling itself: ROM calls, `BANKM`, the stack position, paging, the AY chip and the second screen. Run it after changing the 128K emulator or the runner:

```sh
tests/fuse/run_fuse.sh /path/to/scratch_dir ../tests/g00_probe128.asm
```

It should show `ROM OK 1234`, `PAGE 16`, `SP OK`, `BANK OK`, `AY OK`, a dot near the bottom right, a red bar across row 21, and a green border. It waits for a key, so there is no `0 OK` line.

In the emulator, `Spectrum128` in `test_lib.py` keeps a log of AY writes (`ay_log`), reads either screen (`text(screen=7)`, `bank(n)`), has a `kempston` byte, and has `run_frames(n)` for programs that never return. It starts in the state a tape program sees, with the 48K BASIC ROM paged in; it does not run the 128K menu or editor. One difference seen: in Fuse, a program that returned to BASIC while showing the second screen was back on the first screen afterwards. The emulator does not do that, so check anything that returns with the second screen showing in Fuse.

### Why it retries: Fuse crashes at start-up

Fuse 1.5.6's Mac front end intermittently crashes while creating its window. The crash report (`~/Library/Logs/DiagnosticReports/Fuse-*.ips`) shows an uncaught Objective-C exception (`-[NSApplication _crashOnException:]`, SIGILL), and Fuse's stderr has the warning `NSWindow drag regions should only be invalidated on the Main Thread! This will throw an exception in the future` at launch. It is a race in Fuse, unrelated to the Z80 programs, and a relaunch normally works. About one program in ten needs a second or third try. A program that fails all four tries is worth a manual look; it is not by itself evidence that the program is broken. Other stderr noise (`Failed to release IOHIDDeviceInterface...`) is harmless.

### Check the results

1. Print what each program should show:
   `.venv/bin/python tests/fuse/expected.py`
   It runs every `PROGRAMS` entry in the test emulator and prints `name | line1 / line2 / ...`. The three bug-hunt programs (`debug_bug`, `debug_bug_fixed`, `debug_bug_probe`) go through the BASIC loader because what they print depends on it. The programs that wait for a key are shown as `(waits for a key ...)`.
2. Look at **every** screenshot and compare it with that line. Screenshots are about 1500 px wide; shrink them first with the built-in tool: `sips -Z 560 shots/<name>.png --out small/<name>.png`, then read the small copies, several at a time. Do not install image packages (Pillow, ImageMagick, Tesseract are not available) to build contact sheets.
3. Read the screen like this. Row 1 is always `Bytes: /private/t` (the loader printing the start of the tape's file name; it is not part of the program's output). The program's own output comes next, one row per line. After a program returns to BASIC the last row reads `0 OK, 40:1`. Ignore the loader line and the `0 OK` line when comparing.

### What a correct run looks like, and the special cases

- Every program that prints must show exactly the expected text and end with `0 OK, 40:1`.
- Two programs wait for a keypress and never return, so they show no `0 OK` line, and that is correct: `wait_key` shows `Press a key:` and the BASIC `LOAD ""` line at the bottom; `key_scan` shows only the loader line. Nothing presses a key, so what they do after a key is **not** checked here.
- `colour` prints no text: it must show a red square near the middle of the screen.
- `print_at` must show a single `X` in the left part of the screen, well below the loader line (it matches `expected.py`, which lists blank rows followed by an `X`).
- `bitbang_tx` has no text; its border turns black. `beep` has no text and no visible change; sound is off, so beep pitch and the bit-bang timing are **not** checked here. Both are only checked for loading and returning without crashing (`beep` returns to BASIC with `0 OK`).
- `debug_bug`, `debug_table_bug` print wrong values on purpose (`1 0 34 0 34`, `28 31 31 0`); the `_fixed` versions must print the corrected values (`1 2 3 4 5`, `31 28 30 31`). `debug_bug_probe` prints addresses (`5CA2`...) that depend on the BASIC loader layout, so a change to the loader or to program size can legitimately move them; compare with `expected.py`, not with the old screenshot.

`g*` programs need a different reading. `expected.py` gives only their text, but many draw colours, borders or pixels instead, so compare those with the description under each listing in the book and with the `g*` tests in `test_lib.py`. Some loop for ever and show no `0 OK` line (`g17_border_red`, `g17_border_cycle`, `g17_border_slow`, `g20_plot_slow`), and those that clear the screen have no `Bytes:` line.

### Last full result

On 2026-12-29 all 83 runnable programs in `lib/` (60 on the 48K, 23 `g*` on the 128K) were built with `pasmo --tapbas`, run in Fuse and checked; every one matched. Nine needed a second launch because of the start-up crash. That count is a snapshot, not a rule; re-run after any change.

### What this does not cover

Exact timing and frequencies, loading from a real tape (the tape is loaded by Fuse's own tape handling), what `wait_key` and `key_scan` do once a key is pressed, and the five routine-only files except through the programs that include them.
