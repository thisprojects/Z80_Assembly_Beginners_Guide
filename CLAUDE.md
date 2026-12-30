# Z80 Assembly Beginner's Guide

A book (`z80_book.html`) that teaches Z80 assembly on the ZX Spectrum, plus the code it uses.

- The zx-editor (the sibling `zx-editor` repo, which makes the book's graphics and music) is online at https://zx-editor.vercel.app/. Point readers there, not at a local server.
- `z80_book.html`: the book. Code listings are `<pre><code>` blocks with syntax-highlight `<span>`s.
- `lib/*.asm`: a complete, runnable version of every program in the book (the book's intro says so). Files with no `ORG`/entry point of their own (`debug_output`, `divide`, `assert_a_equals`, `fatal`, `debug_hex`) are routine listings that other programs `INCLUDE`. `ship_data.asm` is a zx-editor UDG export ("data only"), included by `g19_zxe_udg`; do not edit it by hand. `zx-editor`'s `__tests__/asm/guide.test.ts` checks it against the exporter. `input.asm` (keys and Kempston, chapter 22), `screen.asm` (screen addresses, chapter 24), `screen128.asm` (the same for two screens, replacing it from chapter 27) `masked.asm` (masked sprites, chapter 26), `plot.asm` (one pixel) and `random.asm` (both chapter 28), and `objects.asm`, `player.asm`, `bullet.asm`, `shots.asm` and `alien.asm` (chapter 29), `boom.asm`, `stars.asm` and `hits.asm` (chapter 30), `ay.asm` (chapter 31), `square.asm`, `sfx.asm` and `masked_fast.asm` (chapter 32; the last replaces `masked.asm` from `comet_04` on), `font.asm`, `panel.asm`, `game.asm` and `title.asm` (chapter 33), and `waves.asm`, `level.asm`, `tuning.asm` and `title_bank.asm` (chapter 34) are the same kind of file, shown whole in the book for programs to `INCLUDE`. `ship_sprite.asm`, `fighter_sprite.asm`, `bullet_sprite.asm`, `alien_sprite.asm` and `boom_sprite.asm` are zx-editor Player Sprite exports; do not edit them by hand (the same `guide.test.ts` checks them).
- `lib/theme_lib.asm` and `lib/beat_lib.asm` are zx-editor Music Editor library exports (the tune without and with drums); do not edit them by hand. `guide.test.ts` checks them. They are not shown in the book.
- `lib/comet.chr` (96 characters, 8 bytes each) and `lib/title.scr` (a 6912-byte screen) are the book's font and title picture, in the formats the zx-editor Charset and Scene editors export. No test compares them with the editor.
- `examples/`: early example files.
- `tests/test_lib.py`: automated tests (emulated Z80 + real Spectrum ROM). See `tests/README.md`.
- `tests/fuse/`: the Fuse check described below.
- `tools/` is gitignored (it holds the `rgbds` binaries). Do not put project scripts there.
- Throwaway files (taps, screenshots, scratch scripts) go in the scratchpad or another scratch directory, never in the repo.

## Git

**Never commit or push anything.** The user makes all commits. Leave changes in the working tree, in this repo and in `zx-editor`.

**Do not create branches.** Do all of the work on `main`, in this repo and in `zx-editor`.

## Conventions for code examples

- Chapters 1-16 target the ZX Spectrum 48K. The graphics and games section (`intent/graphics-and-games.md`, programs named `gNN_name.asm` and the game milestones `comet_NN.asm`) targets the **128K**. The `gNN_` and `comet_` prefixes are what make both test layers use a 128K, so use it for every program in that section and nowhere else.
- Everything is assembled with **pasmo** (`sjasmplus` is only a cross-check in the tests).
- In 128K programs: code and stack stay below `$C000` (the test limit is 16K from `0x8000`). `comet_05` also fills bank 0 from the tape: it pads to `$C000` with `DEFS` and `INCBIN`s the title picture there (listed in `BANK0` in `test_lib.py`); when writing port `$7FFD`, keep `BANKM` (`$5B5C`) in step and never set bit 5; do not page bank 5 or 2 in at `$C000` (the test emulator reports it as a fault).
- In chapters 1-16, a complete program starts with `ORG 0x8000`, calls `CALL debug_init` before printing anything, ends with `INCLUDE "debug_output.asm"` and then `END 0x8000`. `END <address>` is what makes `pasmo --tapbas` build a loader that runs the code. Without it the code loads but never runs.
- `gNN_` and `comet_` programs also use `ORG 0x8000` and `END 0x8000`, but not `debug_output.asm`: they draw on the screen themselves. See the rules in `intent/graphics-and-games.md`.
- A listing in the book that has both `ORG` and `END` must match its `lib/` file line for line (comments and whitespace aside). A program the book shows in several pieces (e.g. `string_tools`: the first piece has `ORG`, the last has `END`) is one `lib/` file made of all the pieces in order.
- When you add a runnable example: put the complete file in `lib/`, make the book listing match it, add its name to `PROGRAMS` in `tests/test_lib.py` with a test that checks its screen output, then run both test layers below. A "Try" exercise in chapters 17 onwards needs its own `@tries(...)` test.
- A program shown only in fragments has its unshown lines listed in `NOT_SHOWN` in `test_lib.py`.
- From chapter 17 on, a listing that is a whole file has `<p class="filename">name.asm</p>` above it. A program there shown only as changes to the one before (most of chapter 22) is listed in `CHANGES_ONLY`.

## Two layers of testing

1. **Automated** (fast, no GUI): `.venv/bin/python tests/test_lib.py` (or `... test_lib.py name1 name2` for some). Needs `pasmo`, `sjasmplus`, the Python `z80` package in `.venv`, and a 48K ROM (found inside Fuse.app, or set `Z80_ROM=/path/to/48.rom`). `g*` and `comet_*` programs also need the two 128K ROMs, looked for beside the 48K one (or set `Z80_ROM128_0` and `Z80_ROM128_1`). Do not `pip install` anything into the venv or elsewhere to make something work; if a package is missing, say so and let the user decide. Note that most tests assemble with plain `pasmo` (a raw binary loaded straight at 0x8000), not `--tapbas`, so this layer does not exercise the BASIC loader or the `END` entry point.
2. **Fuse** (slow, real emulator, covers the `--tapbas` path): described next. Run it after adding or changing any `lib/` program, and before saying all the programs work.

## Testing in Fuse

Fuse runs fine from the command line on this Mac (Fuse 1.5.6, macOS 13, `/Applications/Fuse.app/Contents/MacOS/Fuse`). Do not say it cannot be run; do not wait for computer-use tools.

### Run it

```sh
tests/fuse/run_fuse.sh /path/to/scratch_dir                    # everything, including the key press checks
tests/fuse/run_fuse.sh /path/to/scratch_dir loops first        # just some
tests/fuse/run_fuse.sh /path/to/scratch_dir --self-test        # wrong expectations must be caught
```

It passes or fails by itself (exit code 0 or 1); nothing needs comparing by eye. Run the full set in the background (it takes longer than a foreground command may run) and wait for the completion notice rather than polling. Do not run two copies at once.

`tests/fuse/check.py` builds each program once with `pasmo --tapbas`, runs that tape in the test emulator to get the expected screen, then runs it in Fuse and reads screenshots until two running agree with it: all 256x192 pixels, their colours and the border. Three run at once, and each program is prepared while the ones before it run. Static pictures run at 1000% speed. `tests/fuse_tests.md` records what was done to make the check fast, and why.

`--skip-unchanged` leaves out Fuse for a program whose tape, expected screens, `check.py` and Fuse are all as they were when it last passed (recorded in `tests/fuse/.passed.json`, not in git). Use it while working; run without it before saying all the programs work. Each run writes `timing.tsv` (seconds to prepare and to run each program, and launches) to the output folder.

Fuse starts with whatever settings were last saved in it, and a graphics filter such as 2xSaI makes every screen fail. So every launch passes `OPTIONS` (in `check.py`), which sets the display and speed and stops the run saving anything.

 Do not add `--auto-load` to the Fuse command (this build rejects it), and `--help` prints nothing on this build.

- Fuse smooths the picture at its window size, so a pixel only has to be nearer to its own colour than to the other colour of its square; a colour filling at least 2x2 pixels of a square must also appear exactly, brightness included (thinner strokes never reach full colour, so their brightness is not checked).
- The `Bytes:` line and `0 OK` report are part of the comparison. The loader line depends on the tape's path, which is why the emulator loads the very tape that Fuse does.
- Flashing squares are accepted in either phase.
- A picture that never stops changing is listed in `MOVING_PICTURES`, with the number of frames it takes to pass through every state: each shot must be a state the emulator passed through, and two must differ. `MAY_VANISH` allows the flickering one to be caught rubbed out, and `SLOW` gives a program more frames before its picture settles.
- A program that never repeats, or repeats too slowly (`comet_03`, `comet_04`, the `g34_*`) is listed in `STOP_AFTER`: the check builds a copy that freezes after that many turns of its main loop and compares that screen exactly. The copy relies on the loop ending `CALL flip` / `JR main`.
- `VARIANTS` adds a case made from a program with one line removed: `comet_05_playing` skips the title screen, so the game itself is compared and not only its title.
- Borders that keep changing have their own rules in `MOVING_BORDERS`: `g17_border_cycle` (all eight colours), `g17_border_slow` (one colour, seen to change), `g20_plot_slow` (red over black), `g24_compare` (red, a thin green band, black), `g27_budget` (red, blue, black). A new program like that needs a rule there.
- Only the pictures at the end are checked. What `wait_key` and `key_scan` do after a key, and anything about sound, is not.
- A failing program's last screenshot is in `OUT/shots/`, and the line says what differed.

### Frame rate

The test emulator does not slow down for memory contention, so it cannot say whether a game loop keeps 50 pictures a second: `comet_03` with four aliens passed there and ran late on three frames in four in Fuse. `tests/fuse/frame_rate.py` counts late loops in Fuse and shows the answer as a border colour. A full `check.py` run includes it. **Any claim in the book about speed or frame rate needs a case there.**

```sh
.venv/bin/python tests/fuse/frame_rate.py /path/to/scratch_dir comet_03
```

### 128K programs

`tests/g00_probe128.asm` checks the 128K tooling itself: ROM calls, `BANKM`, the stack position, paging, the AY chip and the second screen. Run it after changing the 128K emulator or the runner:

```sh
tests/fuse/run_fuse.sh /path/to/scratch_dir g00_probe128
```

It should pass. On screen: `ROM OK 1234`, `PAGE 16`, `SP OK`, `BANK OK`, `AY OK`, a dot near the bottom right, a red bar across row 21 and a green border.

In the emulator, `Spectrum128` in `test_lib.py` keeps a log of AY writes (`ay_log`), reads either screen (`text(screen=7)`, `bank(n)`), has a `kempston` byte, and has `run_frames(n)` for programs that never return. It starts in the state a tape program sees, with the 48K BASIC ROM paged in; it does not run the 128K menu or editor. One difference seen: in Fuse, a program that returned to BASIC while showing the second screen was back on the first screen afterwards. The emulator does not do that, so check anything that returns with the second screen showing in Fuse.

### Key presses

The terminal has no macOS permission to send keys to Fuse, so simulated key events are silently ignored. `tests/fuse/key_after_return.py OUT_DIR` presses a key with Fuse's debugger instead, by setting the ROM's `LAST_K` and `FLAGS`, and checks chapter 17's claims about the border after a key on a 128K. A full `check.py` run includes it. This method reaches the ROM's key handling only, not programs that read port `0xFE` themselves.

### Why it retries: Fuse crashes at start-up

Fuse 1.5.6's Mac front end intermittently crashes while creating its window. The crash report (`~/Library/Logs/DiagnosticReports/Fuse-*.ips`) shows an uncaught Objective-C exception (`-[NSApplication _crashOnException:]`, SIGILL), and Fuse's stderr has the warning `NSWindow drag regions should only be invalidated on the Main Thread! This will throw an exception in the future` at launch. It is a race in Fuse, unrelated to the Z80 programs, and a relaunch normally works. With three running at once, about one program in five needs more than one try. The checker retries by itself. A program that fails all eight tries is worth a manual look; it is not by itself evidence that the program is broken. Other stderr noise (`Failed to release IOHIDDeviceInterface...`) is harmless.

### Last full result

On 2026-12-30 all 177 screens (175 programs in `lib/`, `comet_05` in play and the 128K probe), both key press checks and all 19 frame-rate cases passed. 41 programs needed more than one launch. The run took about 7 minutes. That is a snapshot, not a rule; re-run after any change.

The programs of chapters 1-27 were also run once with `--machine plus2`, `plus2a` and `plus3` (screens only, no key presses). All matched except `wait_key`, which works but leaves the loader's `LOAD ""` line showing. On 2026-12-30 the programs from chapter 28 on, and `comet_05` in play, were run on all three too: all 49 screens matched on each. `check.py` has no option for this.

Each Fuse launch on this Mac leaves a graphics object in the kernel (`ioclasscount IOGPUGLDrawableUserClient`) that only a restart frees; after thousands of launches they held a large share of wired memory.

### What this does not cover

Exact timing and frequencies, loading from a real tape (the tape is loaded by Fuse's own tape handling), what `wait_key` and `key_scan` do once a key is pressed, sound, and the routine-only files except through the programs that include them.
