# lib tests

Assembles every file in `lib/` (pasmo, as the book does, and sjasmplus as a cross-check), then runs
them on an emulated Z80 with the **real 48K Spectrum ROM** and checks what ends up on screen:
printed text, attributes, border colours, key input, beeper edges, and the register results of
`divide`, `print_number` and `assert_a_equals`. It also checks the arithmetic, sorting, queue,
BCD, interrupt, keyboard-scan and bit-banging programs from the later chapters, the vector-table
interrupt (IM 2), and several instruction snippets quoted in the book's text.

For the game chapters (17 onwards) it checks what each `gNN_*` program draws, that the book's listings
match `lib/`, the drawing time the book quotes, and the emulated 128K itself (paging, both screens, AY,
joystick, keys).

Needs `pasmo` and `sjasmplus` on the PATH, the Python `z80` package, and a 48K ROM image
(found automatically inside Fuse.app on macOS, or set `Z80_ROM=/path/to/48.rom`). Programs named `gNN_*`
run on an emulated 128K, which also needs `128-0.rom` and `128-1.rom` (same folder, or `Z80_ROM128_0`
and `Z80_ROM128_1`):

    python3 -m venv .venv && .venv/bin/pip install -r tests/requirements.txt
    .venv/bin/python tests/test_lib.py              # all tests
    .venv/bin/python tests/test_lib.py loops beep   # some tests by name

The bug-hunt programs are loaded through the BASIC loader produced by `--tapbas`, because what they print
depends on it. The ROM's tape-reading routine is replaced, so real tape loading is not covered.

Not covered: frequencies, memory contention (so timings are approximate), tape loading, and the "Try"
exercises in the book. Listings of chapters 1-16 are not compared with `lib/` here.
