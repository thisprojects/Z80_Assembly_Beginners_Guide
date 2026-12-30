# lib tests

Assembles every file in `lib/` (pasmo, as the book does, and sjasmplus as a cross-check), then runs
them on an emulated Z80 with the **real 48K Spectrum ROM** and checks what ends up on screen:
printed text, attributes, border colours, key input, beeper edges, and the register results of
`divide`, `print_number` and `assert_a_equals`. It also checks the arithmetic, sorting, queue,
BCD, interrupt, keyboard-scan and bit-banging programs from the later chapters, the vector-table
interrupt (IM 2), and several instruction snippets quoted in the book's text.

For the game chapters (17 onwards) it checks what each `gNN_*` and `comet_*` program draws, that the book's listings
match `lib/`, every "Try" exercise (the reader's edit is made to a copy of the source and run), the
drawing time the book quotes, and the emulated 128K itself (paging, both screens, AY, joystick, keys).

For chapters 1-16 it checks that every complete listing in the book is a file in `lib/`. Programs shown only
in fragments have the lines the book leaves out recorded in `NOT_SHOWN` in `test_lib.py`.

Needs `pasmo` and `sjasmplus` on the PATH, the Python `z80` package, and a 48K ROM image
(found automatically inside Fuse.app on macOS, or set `Z80_ROM=/path/to/48.rom`). Programs named `gNN_*` and `comet_*`
run on an emulated 128K, which also needs `128-0.rom` and `128-1.rom` (same folder, or `Z80_ROM128_0`
and `Z80_ROM128_1`):

    python3 -m venv .venv && .venv/bin/pip install -r tests/requirements.txt
    .venv/bin/python tests/test_lib.py              # all tests
    .venv/bin/python tests/test_lib.py loops beep   # some tests by name

The bug-hunt programs are loaded through the BASIC loader produced by `--tapbas`, because what they print
depends on it. The ROM's tape-reading routine is replaced, so real tape loading is not covered.

Not covered: frequencies, memory contention (so timings are approximate, and frame rates are checked in Fuse by
`fuse/frame_rate.py`), tape loading, and the order of
lines within fragment listings. `lib/ship_data.asm`, the `lib/*_sprite.asm` files and the tunes (`lib/*_lib.asm`) are compared with the editor's
exporters by `zxe/__tests__/asm/guide.test.ts` in `zx-editor`. `lib/comet.chr` and `lib/title.scr` are only checked
for size and for what the programs draw from them. Sound is checked as the values written to the AY chip and when;
nothing listens to it.

## The Fuse check

    tests/fuse/run_fuse.sh /path/to/scratch_dir              # everything
    tests/fuse/run_fuse.sh /path/to/scratch_dir first loops  # some programs
    tests/fuse/run_fuse.sh /path/to/scratch_dir --self-test  # wrong expectations must be caught
    tests/fuse/run_fuse.sh /path/to/scratch_dir --skip-unchanged  # only what changed since it passed

Runs each program in the real Fuse emulator and passes or fails by itself, comparing every pixel, colour and
the border with what the emulator above produces. A full run also checks what the border does after a key
press on a 128K (`tests/fuse/key_after_return.py`) and whether the game loops keep their frame rate
(`tests/fuse/frame_rate.py`). It needs macOS and Fuse.app. It cannot press keys or move a
joystick in the running programs, so controls are only tested on the emulator. Details are in `CLAUDE.md`, and what
makes it fast is in `fuse_tests.md`.
