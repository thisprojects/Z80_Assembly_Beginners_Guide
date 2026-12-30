# Intent: a "Graphics and Games" section for the beginners guide

Status: **done**. Phase 0.1 (`zx-editor`) and
0.2 (128K tooling) and 0.3 (experiments) are done. Parts A to C and chapters 27 to 34 are written: the game is complete. Chapter 35, "Where to go next", is written too. The section is finished, in `lib/g17_*` to
`lib/g34_*`, `lib/comet_01.asm` to `lib/comet_05.asm` and the book.

## Goal

Add a section to the guide that takes a beginner from "turn the border red" to a finished
space shooter over a scrolling starfield, with AY sound and music.

The approach follows Jonathan Cauldwell's *How to Write ZX Spectrum Games*:

- Start with the simplest thing that works, even if it is slow or flickers.
- Let the reader see the problem before showing the fix.
- Grow one game a step at a time, so there is something playable early.
- Use the ROM first, then replace it with our own routines when it gets in the way.

We follow the teaching approach only. All text, code, art, music and the game itself are original.

## Decisions already made

| Topic | Decision |
|---|---|
| Machine | ZX Spectrum **128K** |
| Scrolling | Starfield only. Tiled terrain was left out |
| Existing graphics guide | Not used. Everything is written fresh |
| Game size | Complete small game: ship, bullets, enemy waves, collisions, explosions, score, lives, title and game over screens |
| Sound | AY chip effects and music |
| Art and sound | Made with `zx-editor` |
| Controls | O, P, Q, A, Space first, then Kempston |
| Music player | Fix `zx-editor` first; the guide uses its player |

The game is called **Comet Run**.

**The finished game is complete at chapter 34.** Scrolling terrain was left out.

## Rules for every example

1. **One new idea per example.** If it needs two, split it.
2. Each example is a complete program in `lib/`, named `gNN_name.asm` (game milestones `comet_NN.asm`), with `ORG 0x8000` and `END 0x8000`.
3. The book listing matches the file line for line (the existing rule in `CLAUDE.md`), with the file name above it.
   Most of chapter 22 shows only the changes to the program before.
4. Each one says what you should see, what is new, and one thing to try changing.
5. Where an example is slow or flickers, say so. The next example fixes it.
6. Shared routines go into small `INCLUDE` files once the reader has written them.
7. Numbers come before names only once: show `out (254),a`, then introduce `BORDER_PORT equ 254`.

The code under each chapter shows **the new part** of each example **as first planned**. It is not the finished code:
`lib/` and the book are what was built. Where a chapter went differently, an **As built** note says how.

---

## Phase 0: work needed before writing chapters

### 0.1 Fix `zx-editor` (`zxe/utils/musicExport.ts`, `export.ts`)

**Done and committed** (`zx-editor` `f060475`, library label names in `c972498`). Planned in its own file, `zx-editor/intent/export/fixes.md`, which also covers further exporter
problems. The table below is the part this guide depends on.

The first two were confirmed by running `examples/music/music_player_demo.asm`, which has the
same player code, in a Z80 emulator. The rest come from reading the exporter.

| # | Problem | Fix |
|---|---|---|
| E1 | `ay_write` leaves the value in A, so the following `inc a` picks the wrong register. The first note wrote register 169 instead of 1 | Preserve A in `ay_write` |
| E2 | `ld c,b` is used as a channel offset while B still holds the channel, so the offset is 0, 257 or 514. The player overwrites its own code | Set B to 0 before using BC as an offset |
| E3 | Instrument noise is not played, so drums and explosions cannot work | Play noise and build the mixer from tone and noise |
| E4 | The export has its own `ORG`, main loop and `END`, so it cannot be `INCLUDE`d in a game | Add a "library" export: data and player only |
| E5 | The player owns all three channels and rewrites the mixer | Let the game borrow one channel for an effect and give it back |
| E6 | Sprite export with "separate blocks" masks never applies the mask | Fix the helper, or remove the option |
| E7 | Every graphics export uses the same labels and repeats its helper routines, so two exports clash | Add a "data only" export with labels prefixed by the file name |

Done when: a two-pattern tune with drums plays correctly on a 128K in Fuse, and two sprite
exports assemble together in one program.

### 0.2 Make the guide's tooling 128K-aware

**Done.** `tests/g00_probe128.asm` is the check.

- `tests/test_lib.py` emulates a 48K machine. Add port `$7FFD` paging, the second screen and AY register logging.
- `tests/fuse/run_fuse.sh` starts `--machine 48`. Run `g*` programs with `--machine 128`. (It now picks the machine
  from the program's name, and checks the screen itself.)
- Check that a `pasmo --tapbas` program loaded on a 128K can call the ROM routines used below.
- Update `CLAUDE.md` to say the new section targets the 128K.

### 0.3 Two experiments before committing to the later chapters

**Done, 2026-12-29**, in Fuse 1.5.6 as a 128K. Programs: `tests/e01_scroll.asm` and `tests/e02_banks.asm` (their
headers say how to run them). Times are in T-states and include the ROM's interrupt routine.

#### Terrain scroll speed

Copying a 24-column, 192-line window from a buffer to the hidden screen:

| Method | T-states | Code | |
|---|---|---|---|
| `LDIR` a line at a time | 144,000 | small | over two frames on its own |
| 24 `LDI`s in a loop | 105,000 | small | too slow once anything else is added |
| Every line written out | 87,000 | 9.8K | code does not fit beside the buffer |
| **One character row (8 lines) written out, looped** | **90,000** | **450 bytes** | **use this** |
| Stack (`POP`/`PUSH`) | 65,000 | 4K or more | an interrupt writes into the picture; not for this guide |

**25 frames per second, not 50**, as expected. Two frames are 141,800 T-states:

| One terrain frame | T-states |
|---|---|
| Copy the window | 90,000 |
| Draw the 2 new lines from the map | 8,500 |
| 6 masked 16x16 sprites, three bytes wide | 20,900 |
| Music: two ticks (3,300 average, 6,100 worst) | 9,000 |
| **Left for movement, bullets, collisions, sound effects** | **13,400** |

When this was measured the editor exported sprites a column at a time (two columns of two bytes), and six cost
30,500, leaving 3,700. The export was changed afterwards (see below).
The music figure is from the emulator, with a generated tune that starts a note on all three channels on every row.

#### Memory map

- One `pasmo --tapbas` tape fills `0x8000` to `0xFFFF`: the part from `0xC000` lands in bank 0, code there runs, and
  it survives drawing on bank 7. **No custom loader is needed.**
- Sprite data in slowed memory (`0x6000`) costs nothing measurable. The terrain buffer there costs 5,600 more.
- A pre-shifted, masked 16x16 frame is 768 bytes three bytes wide (it was 960 in the old column layout). With four
  shifts (2-pixel steps) it is 384.

| Address | Size | Holds |
|---|---|---|
| `0x6000`-`0x7FFF` | 8K, slowed | Sprite frames, copied or built there at the start. The stack moves out |
| `0x8000`-`0xBFFF` | 16K | Code (about 6K, an estimate), music player and tune (1.3K for the test tune), copy routine, terrain buffer (4.6K), stack |
| `0xC000`-`0xFFFF` | bank 0 | Loaded from tape, used only when not drawing: title screen (6.75K), sprite originals, level map |

The music stays below `0xC000` so it can be called while bank 7 is paged in.

This map was the plan for terrain, and was not needed: the game keeps its code, sprites and music together from
`0x8000`, every sprite has 8 shifts, and only the title picture is in bank 0.

The planned sprite budget that fits the 8K: the ship in 6 frames with 8 shifts (4,608), 8 enemy and explosion frames with 4
shifts (3,072) and 2 bullets with 4 shifts (256), 7,936 in all. Six enemy types each with 8 shifts would not fit.

#### What this changes

1. **The editor's sprite export was fixed** (`zx-editor`, `utils/spriteExport.ts`). It now writes a pixel row at a
   time, three bytes wide for a pre-shifted 16x16, which is the layout measured above. 25.6 uses it directly.
2. **So was its mask.** It was the inverse of the picture, so masking did the same as `OR`. It now also cuts a one
   pixel outline, inside the sprite's own box: draw sprites with a one pixel margin. Chapter 26 uses it.
3. The test emulator allows a program 16K from `0x8000`. It will need to allow bank 0 before the tape holds more.
   (Done for `comet_05`.)

---

## Part A: the screen, using the easy tools

## Chapter 17: The border

### 17.1 `g17_border_red`: one instruction to colour the border
```asm
        ld a,2              ; 2 = red
        out (254),a
forever:
        jr forever
```

### 17.2 `g17_border_return`: return to BASIC, press a key, and the key click puts the old colour back
```asm
        ld a,2
        out (254),a
        ret
```

### 17.3 `g17_border_rom`: a border that stays, using the ROM
```asm
        ld a,4              ; 4 = green
        call 8859           ; ROM: set border
        ret
```

### 17.4 `g17_border_cycle`: all eight colours, too fast to see
```asm
        xor a
loop:
        out (254),a
        inc a
        and 7
        jr loop
```

### 17.5 `g17_border_slow`: slow it down with HALT
```asm
next:
        ld a,(colour)
        inc a
        and 7
        ld (colour),a
        out (254),a
        ld b,50             ; 50 frames = 1 second
wait:
        halt
        djnz wait
        jr next
colour: defb 0
```

## Chapter 18: The background

### 18.1 `g18_cls_blue`: colour the whole background with the ROM
```asm
        ld a,$0F            ; blue paper, white ink
        ld (23693),a        ; permanent colours
        call 3503           ; ROM: clear screen
```

### 18.2 `g18_attr_byte`: one byte colours one 8x8 square
```asm
        ld a,$10            ; red paper, black ink
        ld ($5800),a        ; top left square
```

### 18.3 `g18_attr_row`: colour one row of 32 squares
```asm
        ld hl,$5800
        ld b,32
row:
        ld (hl),$20         ; green paper
        inc hl
        djnz row
```

### 18.4 `g18_attr_fill`: colour all 768 squares without the ROM
```asm
        ld hl,$5800
        ld de,$5801
        ld bc,767
        ld (hl),$08         ; blue paper
        ldir
```

### 18.5 `g18_attr_xy`: find the square at row B, column C
```asm
; in: B = row 0-23, C = column 0-31    out: HL = attribute address
attr_addr:
        ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl           ; row * 32
        ld de,$5800
        add hl,de
        ld e,c
        ld d,0
        add hl,de
        ret
```

### 18.6 `g18_colour_bits`: BRIGHT and FLASH
```asm
        ld a,%01000110      ; bright, black paper, yellow ink
        ld ($5800),a
        ld a,%10000111      ; flashing, black paper, white ink
        ld ($5801),a
```

## Chapter 19: Text and user-defined graphics

**As built:** `g19_zxe_udg` prints all four characters and their positions from one message. The book introduces the
zx-editor in this chapter.

### 19.1 `g19_print_char`: open the screen and print one character
```asm
        ld a,2
        call 5633           ; ROM: open upper screen
        ld a,'A'
        rst 16
```

### 19.2 `g19_print_at`: print at a row and column
```asm
        ld a,22             ; AT
        rst 16
        ld a,10             ; row
        rst 16
        ld a,15             ; column
        rst 16
        ld a,'*'
        rst 16
```

### 19.3 `g19_print_ink`: print in colour
```asm
        ld a,16             ; INK
        rst 16
        ld a,6              ; yellow
        rst 16
```

### 19.4 `g19_udg_one`: our first picture, one 8x8 ship
```asm
        ld hl,ship_udg
        ld (23675),hl       ; tell the ROM where the UDGs are
        ld a,144            ; first UDG
        rst 16
        ret
ship_udg:
        defb $18,$18,$3C,$7E,$DB,$FF,$66,$42
```

### 19.5 `g19_udg_xy`: a routine to draw it at any row and column
```asm
; in: B = row, C = column
draw_udg:
        ld a,22
        rst 16
        ld a,b
        rst 16
        ld a,c
        rst 16
        ld a,144
        rst 16
        ret
```

### 19.6 `g19_udg_big`: a 16x16 ship from four UDGs
```asm
        ld bc,$0A0F         ; row 10, column 15
        ld a,144
        call udg_at
        inc c
        ld a,145
        call udg_at
        inc b
        dec c
        ld a,146
        call udg_at
        inc c
        ld a,147
        call udg_at
```

### 19.7 `g19_zxe_udg`: draw a ship made in the zx-editor UDG Editor
```asm
        ld hl,ship_udg_data ; from the editor's data-only export
        ld (23675),hl
```
Also covers: the editor, exporting, `INCLUDE`, and the 128K limit of **19** UDGs (the editor allows 21).

## Chapter 20: Pixels with the ROM

### 20.1 `g20_plot_one`: one dot at x, y
```asm
        ld c,128            ; x
        ld b,88             ; y, counted up from the bottom here
        call 8933           ; ROM: PLOT
```

### 20.2 `g20_plot_line`: a row of dots in a loop
```asm
        ld c,0
line:
        push bc
        ld b,88
        call 8933
        pop bc
        inc c
        jr nz,line
```

### 20.3 `g20_plot_sprite_row`: turn the 8 bits of one byte into 8 dots
```asm
        ld a,%10110101
        ld b,8
bit_loop:
        rlca                ; next bit into carry
        push af
        push bc
        call c,plot_here
        pop bc
        pop af
        ld hl,x
        inc (hl)
        djnz bit_loop
```

### 20.4 `g20_plot_sprite`: a whole sprite at any x, y (works, and is very slow)
```asm
        ld hl,ship
        ld b,8              ; 8 rows
rows:
        ld a,(hl)
        inc hl
        call plot_row
        ld a,(x0)
        ld (x),a
        ld a,(y)
        dec a               ; down the screen
        ld (y),a
        djnz rows
```

### 20.5 `g20_plot_slow`: use the border to see how long drawing takes
```asm
        ld a,2
        out (254),a         ; red while drawing
        call plot_sprite
        xor a
        out (254),a
```
This border timing trick is used for the rest of the section.

## Part B: movement and control

## Chapter 21: Moving things

### 21.1 `g21_move_smear`: move right and leave a trail
```asm
        ld c,0
step:
        ld b,10
        call draw_udg
        inc c
        ld a,c
        cp 32
        jr nz,step
```

### 21.2 `g21_move_erase`: rub out before moving
```asm
        call erase_udg      ; prints a space
        inc c
        call draw_udg
```

### 21.3 `g21_move_halt`: one step per frame
```asm
        halt
        call erase_udg
        inc c
        call draw_udg
```

### 21.4 `g21_move_vars`: keep the position in memory
```asm
        ld hl,ship_col
        inc (hl)
        ld a,(hl)
ship_row: defb 20
ship_col: defb 0
```

### 21.5 `g21_move_bounce`: turn round at the edges
```asm
        ld a,(ship_col)
        ld hl,dx
        add a,(hl)
        ld (ship_col),a
        cp 31
        jr z,flip
        or a
        jr nz,done
flip:
        ld a,(hl)
        neg
        ld (hl),a
done:
```

## Chapter 22: Controls

**As built:** Milestone 1 is headed "First Flight" in the book. It moves the ship one square every three frames.

### 22.1 `g22_key_one`: is P pressed? Change the border
```asm
        ld bc,$DFFE         ; keys P O I U Y
        in a,(c)
        bit 0,a             ; 0 means pressed
        jr nz,not_p
        ld a,2
        out (254),a
not_p:
```

### 22.2 `g22_key_move`: O and P move the ship
```asm
        ld bc,$DFFE
        in a,(c)
        bit 1,a
        call z,move_left
        ld bc,$DFFE
        in a,(c)
        bit 0,a
        call z,move_right
```

### 22.3 `g22_key_edges`: stop at the edges
```asm
move_left:
        ld hl,ship_col
        ld a,(hl)
        or a
        ret z
        dec (hl)
        ret
```

### 22.4 `g22_key_four`: add Q (up) and A (down)
```asm
        ld bc,$FBFE         ; Q W E R T
        in a,(c)
        bit 0,a
        call z,move_up
        ld bc,$FDFE         ; A S D F G
        in a,(c)
        bit 0,a
        call z,move_down
```

### 22.5 `g22_read_input`: gather all controls into one byte
```asm
; out: A bits 0 left, 1 right, 2 up, 3 down, 4 fire (1 = pressed)
read_keys:
        ld e,0
        ld bc,$DFFE
        in a,(c)
        bit 1,a
        jr nz,no_left
        set 0,e
no_left:
        ld a,e
        ret
```

### 22.6 `g22_kempston`: the same byte from a joystick
```asm
        in a,(31)           ; 1 = pressed, order: right left down up fire
        bit 1,a             ; left?
```
**Milestone 1:** `comet_01`, a ship you can fly around a black screen.

## Part C: drawing it ourselves

## Chapter 23: Screen memory

### 23.1 `g23_byte`: put 8 pixels on screen with one load
```asm
        ld a,%10101010
        ld ($4000),a
```

### 23.2 `g23_fill_slow`: watch the screen fill, to see its strange order
```asm
        ld hl,$4000
        ld bc,6144
fill:
        ld (hl),$FF
        inc hl
        dec bc
        halt
        ld a,b
        or c
        jr nz,fill
```
(About two minutes. Try removing every 32nd `halt` as an exercise.)

### 23.3 `g23_char_down`: 8 lines of one square are 256 bytes apart
```asm
        ld hl,$4000
        ld de,ship
        ld b,8
line:
        ld a,(de)
        ld (hl),a
        inc de
        inc h               ; one pixel line down
        djnz line
```

### 23.4 `g23_next_line`: move down correctly anywhere on the screen
```asm
next_line:
        inc h
        ld a,h
        and 7
        ret nz
        ld a,l
        add a,32
        ld l,a
        ret c
        ld a,h
        sub 8
        ld h,a
        ret
```

### 23.5 `g23_scr_addr`: turn x, y into a screen address
```asm
; in: B = y (0-191), C = x (0-255)    out: HL = screen address
scr_addr:
        ld a,b
        and 7
        or $40
        ld h,a
        ld a,b
        rra
        rra
        rra
        and $18
        or h
        ld h,a
        ld a,b
        rla
        rla
        and $E0
        ld l,a
        ld a,c
        rra
        rra
        rra
        and $1F
        or l
        ld l,a
        ret
```
Taught as three small steps with bit diagrams. It reuses the bit instructions from chapters 4 and 5.

## Chapter 24: Our own sprite routine

**As built:** `screen.asm` (from chapter 23) is introduced here. `g24_erase` moves the ship up and down and waits, to show the flicker.

### 24.1 `g24_sprite8`: 8x8 at any y, x on a column boundary
```asm
        call scr_addr
        ld de,ship
        ld b,8
draw:
        ld a,(de)
        ld (hl),a
        inc de
        call next_line
        djnz draw
```

### 24.2 `g24_sprite16`: two bytes wide
```asm
draw16:
        ld a,(de)
        ld (hl),a
        inc de
        inc l
        ld a,(de)
        ld (hl),a
        inc de
        dec l
        call next_line
        djnz draw16
```

### 24.3 `g24_compare`: ROM PLOT against our routine, using border timing
```asm
        ld a,2
        out (254),a
        call plot_sprite
        ld a,4
        out (254),a
        call draw_sprite
```

### 24.4 `g24_erase`: move up and down with erase and draw (it flickers)
```asm
        halt
        call erase_sprite
        ld hl,ship_y
        dec (hl)
        call draw_sprite
```

### 24.5 `g24_xor`: draw twice to erase
```asm
        ld a,(de)
        xor (hl)
        ld (hl),a
```

### 24.6 `g24_colour`: colour the squares under the sprite, and meet colour clash
```asm
        call attr_addr
        ld (hl),$45         ; bright cyan
        inc l
        ld (hl),$45
```
The play area stays one colour after this, to avoid clash.

## Chapter 25: Smooth movement, any x

### 25.1 `g25_shift_one`: slide one byte across two bytes
```asm
        ld d,$FF            ; the picture
        ld e,0              ; spill
        ld b,3              ; shift 3 pixels
shift:
        srl d
        rr e
        djnz shift
```

### 25.2 `g25_shift_sprite`: an 8x8 sprite at any x
```asm
        ld a,c
        and 7               ; how far into the byte?
        ld b,a
        jr z,no_shift
```

### 25.3 `g25_shift16`: 16 wide, spilling into a third byte
```asm
        srl d
        rr e
        rr c                ; third byte
```

### 25.4 `g25_preshift_make`: build the 8 shifted copies once, at the start
```asm
        ld b,8              ; 8 copies
make:
        push bc
        call copy_shifted
        pop bc
        djnz make
```

### 25.5 `g25_preshift_draw`: pick the copy from x, then just copy bytes
```asm
        ld a,c
        and 7
        add a,a             ; table of words
        ld e,a
        ld d,0
        ld hl,shift_table
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)           ; DE = the right copy
```

### 25.6 `g25_zxe_sprite`: use pre-shifted data exported by the zx-editor Player Sprite Editor
```asm
        INCLUDE "ship_sprite.asm"   ; ship_frame0_shift0 to ship_frame0_shift7
```
The data is stored a pixel row at a time. Every shifted copy is one byte wider than the sprite.
Includes a memory count: 8x speed costs 8x the space.

## Chapter 26: Masks and animation

**As built:** `masked.asm` draws the frame given in A, so `g26_anim_bank` picks a frame number, not an address.

### 26.1 `g26_overwrite_problem`: a sprite wipes a black box in a background
```asm
        ld a,(de)
        ld (hl),a           ; destroys what was there
```

### 26.2 `g26_or_problem`: OR merges, but the background shows through
```asm
        ld a,(de)
        or (hl)
        ld (hl),a
```

### 26.3 `g26_mask_one`: cut a hole, then fill it, for one byte
```asm
        ld a,(hl)
        and c               ; C = mask
        or b                ; B = picture
        ld (hl),a
```

### 26.4 `g26_mask_sprite`: a full masked 16x16 sprite from the editor
```asm
; the editor's data is pairs: mask, then picture
        ld a,(de)           ; mask
        and (hl)
        inc de
        ld c,a
        ld a,(de)           ; picture
        or c
        ld (hl),a
```

### 26.5 `g26_anim_two`: swap between two frames (engine flame)
```asm
        ld a,(frame)
        xor 1
        ld (frame),a
```

### 26.6 `g26_anim_delay`: animate slower than you move
```asm
        ld hl,anim_timer
        dec (hl)
        jr nz,same_frame
        ld (hl),6
        call next_frame
same_frame:
```

### 26.7 `g26_anim_bank`: choose the frame from the direction (ship tilts left or right)
```asm
        ld hl,ship_frame_mid
        bit 0,a             ; left held?
        jr z,not_left
        ld hl,ship_frame_left
not_left:
```

## Part D: no more flicker (128K)

## Chapter 27: Double buffering

**As built:** `screen128.asm` replaces `screen.asm`. `g27_erase_two` keeps one old position per screen and picks it with bit 7 of
`screen_base`. Six ships fit in one frame in Fuse; eight do not.

### 27.1 `g27_page_bank`: page a RAM bank into `$C000`
```asm
BANKM   equ $5B5C           ; copy of the last value sent to $7FFD
        di
        ld a,(BANKM)
        and $F8
        or 1                ; bank 1
        ld (BANKM),a
        ld bc,$7FFD
        out (c),a
        ei
```
Explains banks, why the stack must sit below `$C000`, and why bit 5 must never be set.

### 27.2 `g27_show_shadow`: draw on the hidden screen (bank 7), then show it
```asm
        ld a,(BANKM)
        or 8                ; bit 3: display bank 7
        ld (BANKM),a
        ld bc,$7FFD
        out (c),a
```

### 27.3 `g27_flip`: swap screens every second
```asm
flip:
        ld a,(BANKM)
        xor 8
        ld (BANKM),a
        ld bc,$7FFD
        out (c),a
        ret
```

### 27.4 `g27_draw_hidden`: make the sprite routine draw on whichever screen is hidden
```asm
        ld a,b
        and 7
        ld hl,screen_base   ; $40 or $C0
        or (hl)
```

### 27.5 `g27_erase_trail`: the classic mistake, trails appear

(Written with the ship moving down, 4 lines a step: moving sideways in small steps left no visible trail.)
```asm
        call erase_at_last_position   ; wrong: that was on the other screen
        call draw_sprite
        halt
        call flip
```

### 27.6 `g27_erase_two`: remember what was drawn on each screen
```asm
        ld hl,old_pos_0
        ld a,(screen_num)
        or a
        jr z,got
        ld hl,old_pos_1
got:
```

### 27.7 `g27_main_loop`: the loop the game will use
```asm
main:
        call erase_all
        call move_all
        call draw_all
        halt
        call flip
        jr main
```

### 27.8 `g27_budget`: how much fits in one frame
```asm
        ld a,1
        out (254),a
        call draw_all
        xor a
        out (254),a
```

## Part E: building the game

## Chapter 28: A scrolling starfield

**As built:** The finished game uses 12 stars, not 20, from `stars.asm` (chapter 30).

### 28.1 `g28_star_one`: one dot falls down the screen
```asm
        ld hl,star_y
        inc (hl)
        ld a,(hl)
        cp 192
        jr c,ok
        ld (hl),0
ok:
```

### 28.2 `g28_star_table`: twenty stars from a table
```asm
        ld ix,stars
        ld b,20
each:
        call move_star
        inc ix
        inc ix
        djnz each
stars:  defs 40             ; y, x for each
```

### 28.3 `g28_random`: scatter them with pseudo-random numbers
```asm
random:
        ld hl,(seed)
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de           ; seed * 5
        inc hl
        ld (seed),hl
        ld a,h
        ret
seed:   defw 1
```

### 28.4 `g28_parallax`: two speeds give depth
```asm
        ld a,(ix+0)
        add a,(ix+2)        ; speed 1 or 2
        ld (ix+0),a
```

**Milestone 2:** `comet_02`, the animated ship over a moving starfield, double buffered.

(As written, stars are drawn with `XOR`, so that drawing one again removes it.)

## Chapter 29: Bullets and aliens

**As built:** The enemies are called aliens. Everything that moves is an 8-byte "object" that remembers where it was drawn on each
screen (`objects.asm`). There are 6 bullets and, in the demos, 5 aliens. `g29_enemy_zigzag` takes its step from the
alien's height, with a 16-entry table.

### 29.1 `g29_bullet_one`: fire one bullet
```asm
        ld a,(bullet_on)
        or a
        ret nz              ; one at a time
        inc a
        ld (bullet_on),a
```

### 29.2 `g29_bullet_move`: it flies up and switches off
```asm
        ld a,(bullet_y)
        sub 4
        jr c,bullet_off
        ld (bullet_y),a
```

### 29.3 `g29_bullet_table`: several bullets with IX
```asm
BUL_SIZE equ 3              ; on, x, y
        ld ix,bullets
        ld de,BUL_SIZE
        ld b,4
each:
        bit 0,(ix+0)
        call nz,move_bullet
        add ix,de
        djnz each
```

### 29.4 `g29_fire_delay`: stop one press firing a solid stream
```asm
        ld hl,cooldown
        ld a,(hl)
        or a
        jr z,can_fire
        dec (hl)
        ret
can_fire:
```

### 29.5 `g29_enemy_one`: an enemy drifts down
```asm
        ld a,(ix+2)
        inc a
        ld (ix+2),a
```

### 29.6 `g29_enemy_table`: many enemies, one routine
```asm
        ld ix,enemies
        ld de,6             ; type, x, y, frame, timer, step
        ld b,6
```

### 29.7 `g29_enemy_zigzag`: movement from a table of offsets
```asm
        ld a,(ix+5)
        inc a
        and 31
        ld (ix+5),a
        ld e,a
        ld d,0
        ld hl,wave_table
        add hl,de
        ld a,(hl)           ; signed x step
```

### 29.8 `g29_enemy_home`: an enemy that steers towards you
```asm
        ld a,(ship_x)
        cp (ix+1)
        jr z,level
        jr c,go_left
        inc (ix+1)
        jr level
go_left:
        dec (ix+1)
level:
```

## Chapter 30: Collisions and explosions

**As built:** The point test uses the middle of the ship. The fair box is 10x10 (`HITBOX`). Explosions are a third object state,
`boom.asm`, lasting 12 frames. The game has 3 aliens.

### 30.1 `g30_hit_point`: is a point inside a box?
```asm
        ld a,(bullet_x)
        sub (ix+1)
        cp 16
        jr nc,miss
```

### 30.2 `g30_hit_box`: do two 16x16 boxes overlap?
```asm
        ld a,(ship_x)
        sub (ix+1)
        add a,15
        cp 31
        ret nc
        ld a,(ship_y)
        sub (ix+2)
        add a,15
        cp 31               ; carry = hit
        ret
```

### 30.3 `g30_hit_fair`: smaller boxes that feel fairer
```asm
        add a,11
        cp 23
```

### 30.4 `g30_bullets_enemies`: check every bullet against every enemy
```asm
        ld b,4
bul_loop:
        push bc
        call check_enemies
        pop bc
        add ix,de
        djnz bul_loop
```

### 30.5 `g30_explode`: a short animation, then gone
```asm
        ld (ix+0),STATE_BOOM
        ld (ix+3),0         ; first explosion frame
```

**Milestone 3:** `comet_03`, you can shoot enemies and they can hit you.

(Measured in Fuse: the loop holds 50 pictures a second with the ship, 3 aliens, 12 stars and the bullets. A fourth
alien made three frames in four late. Sound will need time found for it, probably by making
`draw_masked` faster.)

## Part F: sound and music

## Chapter 31: Sound effects on the AY chip

**As built:** `g31_ay_note` writes the ports directly; `ay_write` arrives in `g31_ay_write`, in `ay.asm`.

### 31.1 `g31_ay_note`: one steady tone
```asm
AY_SEL  equ $FFFD
AY_DATA equ $BFFD
        ld a,0              ; channel A pitch, low byte
        ld e,252            ; about 440 Hz
        call ay_write
        ld a,7              ; mixer: 0 = on
        ld e,%00111110
        call ay_write
        ld a,8              ; channel A volume
        ld e,15
        call ay_write
```

### 31.2 `g31_ay_write`: the helper routine
The music library (chapter 32) calls its own copy `music_ay_write`, so this one can stay when the library is
included. The library's other names start with its file name (`theme_` for `theme_lib.asm`), so none of them clash.
```asm
; in: A = register, E = value    A is preserved
ay_write:
        ld bc,AY_SEL
        out (c),a
        ld b,$BF
        out (c),e
        ret
```

### 31.3 `g31_ay_off`: how to stop the noise
```asm
        ld a,8
        ld e,0
        call ay_write
```

### 31.4 `g31_ay_pitch`: play a scale
```asm
notes:  defw 424,377,336,317,283,252,224,212
```

### 31.5 `g31_ay_channels`: a three-note chord
```asm
        ld a,7
        ld e,%00111000      ; tone on A, B and C
        call ay_write
```

### 31.6 `g31_ay_noise`: white noise
```asm
        ld a,6              ; noise pitch 0-31
        ld e,16
        call ay_write
        ld a,7
        ld e,%00110111      ; noise on A
        call ay_write
```

### 31.7 `g31_sfx_laser`: a sound that changes each frame without stopping the game
```asm
sfx_tick:
        ld a,(sfx_time)
        or a
        ret z
        dec a
        ld (sfx_time),a
```

### 31.8 `g31_sfx_boom`: an explosion from noise and falling volume
```asm
        ld a,(sfx_time)     ; counts 15 down to 0
        ld e,a
        ld a,8
        call ay_write
```

## Chapter 32: Music

**As built:** Both effects share channel C, and a laser never cuts an explosion short (`sfx.asm`). `masked_fast.asm` is new here.

### 32.1 `g32_tune_table`: a tune as a list of notes and lengths
```asm
tune:   defw 424
        defb 12
        defw 336
        defb 12
        defw 0              ; end
```

### 32.2 `g32_tune_frame`: play it one frame at a time while something moves
```asm
main:
        halt
        call tune_tick
        call move_all
        jr main
```

### 32.3 Compose in the zx-editor music editor
Patterns, instruments, order list, speed. Text only: there is no program.

### 32.4 `g32_zxe_play`: play the exported tune
```asm
        call music_init
loop:
        halt
        call music_tick
        jr loop
        INCLUDE "theme_lib.asm"     ; "Export Library"
```

### 32.5 `g32_music_sfx`: lend channel C to an effect, then give it back
```asm
        ld a,2              ; channel C
        call music_lend
        call sfx_boom
        ; when the effect has finished:
        ld a,2
        call music_return
```

### 32.6 `g32_drums`: noise instruments for percussion
```asm
        call music_tick     ; no new code: instruments change
```

**Milestone 4:** `comet_04`, with effects and in-game music.

(Measured in Fuse: with the music, 9 loops in 500 ran late using `masked.asm`, and none with `masked_fast.asm`,
which writes the three bytes of a row out in line. Three aliens stay.)

## Part G: making it a game

## Chapter 33: Score, lives and screens

**As built:** The panel is columns 24-31 and redraws one number a frame (`panel.asm`). The ship is safe for 100 frames after a
crash. Also `font.asm`, `game.asm` and `title.asm`.

### 33.1 `g33_score_rom`: print a number with the ROM
```asm
        ld bc,(score)
        call 6683           ; up to 9999
```

### 33.2 `g33_score_digits`: keep the score as six digits
```asm
score:  defb "000000"
add_digit:
        ld a,(hl)
        add a,b
        cp '9'+1
        jr c,store
        sub 10
        ld (hl),a
        dec hl
        ld b,1
        jr add_digit
store:
        ld (hl),a
        ret
```

### 33.3 `g33_font`: draw digits without the ROM, with a font from the Charset Editor
```asm
font:   INCBIN "comet.chr"  ; 96 characters, 8 bytes each
```

### 33.4 `g33_panel`: a status panel beside the play area
```asm
PLAY_WIDTH equ 24           ; columns 0-23 play, 24-31 panel
```

### 33.5 `g33_lives`: lose a life, flash, be safe for a moment
```asm
        ld hl,lives
        dec (hl)
        jp z,game_over
        ld a,100
        ld (safe_timer),a
```

### 33.6 `g33_title`: show a title picture from the Scene Editor
```asm
        ld hl,title_scr
        ld de,$4000
        ld bc,6912
        ldir
title_scr:
        INCBIN "title.scr"
```

### 33.7 `g33_wait_fire`: wait for release, then press
```asm
release:
        call read_input
        bit 4,a
        jr nz,release
press:
        call read_input
        bit 4,a
        jr z,press
```

### 33.8 `g33_states`: title, play, game over, and back
```asm
start:
        call title_screen
        call new_game
        call play
        call game_over_screen
        jp start
```

### 33.9 `g33_hiscore`: keep the best score of the session
```asm
        ld hl,score
        ld de,best
        ld b,6
compare:
        ld a,(de)
        cp (hl)
        jr c,new_best
        ret nz
        inc hl
        inc de
        djnz compare
```

## Chapter 34: Waves and difficulty

**As built:** `waves.asm` reads a table of delay, type and x (1 falls, 2 weaves, +128 a formation, 0 a pause). A
formation is one table entry. Each time the level ends the speed goes up by 1, to at most `TOPSPEED` (3).
`tuning.asm` holds the formation size, speeds, fire delay, lives, safe time and points; there is no `SHIP_SPEED` or
`BULLET_SPEED`. `comet_05` has 3 enemies at once (so formations are 3 wide; `g34_formation` shows 5), moves them on
every other frame, keeps the title picture in bank 0, and holds 50 pictures a second in Fuse.

### 34.1 `g34_wave_timer`: a new enemy every so often
```asm
        ld hl,spawn_timer
        dec (hl)
        ret nz
```

### 34.2 `g34_wave_script`: levels as data
```asm
; delay, enemy type, x
level1: defb 50,1,32
        defb 25,1,64
        defb 75,2,120
        defb 0
```

### 34.3 `g34_formation`: five ships in a line from one entry
```asm
        ld b,5
spawn:
        call add_enemy
        djnz spawn
```

### 34.4 `g34_harder`: each loop of the level is faster
```asm
        ld a,(loop_count)
        add a,1
        ld (enemy_speed),a
```

### 34.5 `g34_tuning`: all the game's numbers in one place
```asm
SHIP_SPEED   equ 2
BULLET_SPEED equ 4
FIRE_DELAY   equ 8
```

**Milestone 5:** `comet_05`, the complete game on the starfield.

## Part H: scrolling scenery (left out)

Tiled terrain was planned as chapter 35, with a `comet_06` milestone. **Decided on 2026-12-30 to leave it out.** The
book ends at chapter 35, "Where to go next". The measurements in 0.3 are kept in case it is picked up again.

---

## Chapter 35: Where to go next

No new programs. Short notes on interrupt-driven music, unrolled and stack-based drawing,
bosses and power-ups, keys the player can redefine, and AY features not covered.

---

## How the section fits into the book

- New chapters go after chapter 16 and before the Conclusion.
- The contents list, the introduction (which says 48K) and Appendix 2 need updating for port `$7FFD`, the AY ports and any new instructions.
- Chapters 12 and 13 already touch on screen colour, keys and `HALT`. Link back rather than repeat.
- Deliver a part at a time (A to G), each tested before the next starts.

## Done when

- Every example assembles, passes `tests/test_lib.py` and looks right in Fuse on a 128K.
- Listings match `lib/`.
- Each milestone is playable with keys and Kempston.
- A beginner who has finished chapters 1 to 16 meets no unexplained instruction.

## Risks (as they turned out)

| Risk | What happened |
|---|---|
| Sprite data does not fit | It fits, with 8 shifts each. Frame time was the limit instead: 3 aliens, and `masked_fast.asm` |
| Screen 1 and a paged data bank cannot both sit at `$C000` | Only the title picture is in bank 0, copied while no game is running |
| About 120 programs is a lot of writing and testing | All written and tested |
