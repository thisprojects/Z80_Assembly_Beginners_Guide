; Experiment 1 (intent 0.3): what it costs to redraw a 24-column, 192-line terrain window on the hidden screen.
; Each routine runs RUNS times; the number printed is the 50Hz frames that took.
;   time per run in T-states = frames * 70908 / RUNS      (includes the ROM's interrupt routine)
; Run it on a 128K in Fuse: only a real 128K (or Fuse) slows down writes to bank 7.
;
; Rows: 1 nothing   2 LDIR a line   3 24 LDIs in a loop   4 every line written out   5 one character row written out
;       6 two new map lines   7 six sprites, column layout   8 six sprites, three bytes wide
;       9 rows 6+5+7 together   10 row 5 from slow memory   11 row 8 from slow memory
; The results are recorded in intent/graphics-and-games.md, phase 0.3.
;
; Two builds, because both written-out copies do not fit beside the buffer:
;   pasmo --tapbas --equ STACK=0 tests/e01_scroll.asm e01.tap     rows 1-11
;   pasmo --tapbas --equ STACK=1 tests/e01_scroll.asm e01s.tap    rows 1-2: nothing, stack copy

BANKM   EQU 0x5B5C
FRAMES  EQU 0x5C78
RUNS    EQU 200
SCREEN  EQU 0xC000          ; bank 7, the second screen
BUFFER  EQU 0xAC00          ; 24 * 192 bytes of terrain, in memory that is never slowed
SPRITE  EQU 0xBE00          ; 256 bytes of sprite data
SLOW    EQU 0x6000          ; memory the hardware slows down while it draws the picture

    ORG 0x8000

    LD A, 2
    CALL 0x1601
    CALL 0x0DAF
    LD A, 7
    CALL page

    LD HL, nothing
    CALL time_it
    IF STACK
    LD HL, copy_stack
    CALL time_it
ROWS EQU 2
    ELSE
    LD HL, copy_ldir
    CALL time_it
    LD HL, copy_ldi_loop
    CALL time_it
    LD HL, copy_ldi_unrolled
    CALL time_it
    LD HL, copy_ldi_rows
    CALL time_it
    LD HL, new_lines
    CALL time_it
    LD HL, sprites_editor
    CALL time_it
    LD HL, sprites_compact
    CALL time_it
    LD HL, whole_frame
    CALL time_it
    LD HL, copy_from_slow    ; as row 5, but the terrain buffer is at SLOW
    CALL time_it
    LD HL, sprites_from_slow ; as row 8, but the sprite data is at SLOW
    CALL time_it
ROWS EQU 11
    ENDIF

    LD A, 0
    CALL page
    LD B, ROWS
    LD HL, results
    LD C, 1
print:
    PUSH BC
    PUSH HL
    PUSH BC
    LD B, 0
    CALL 0x1A1B              ; ROM: print BC, the row number
    POP BC
    LD A, ' '
    RST 0x10
    LD C, (HL)
    INC HL
    LD B, (HL)
    CALL 0x1A1B              ; ROM: print BC
    LD A, 13
    RST 0x10
    POP HL
    INC HL
    INC HL
    POP BC
    INC C
    DJNZ print
    RET

; in: A = bank to have at 0xC000
page:
    DI
    LD E, A
    LD A, (BANKM)
    AND 0xF8
    OR E
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A
    EI
    RET

; in: HL = routine
time_it:
    LD (call_it + 1), HL
    HALT
    LD HL, (FRAMES)
    LD (start), HL
    LD B, RUNS
again:
    PUSH BC
call_it:
    CALL nothing
    POP BC
    DJNZ again
    LD HL, (FRAMES)
    LD DE, (start)
    OR A
    SBC HL, DE
    EX DE, HL
    LD HL, (next_result)
    LD (HL), E
    INC HL
    LD (HL), D
    INC HL
    LD (next_result), HL
nothing:
    RET

; ---- next pixel line down, HL ------------------------------------------------
NEXT_LINE MACRO
    LOCAL done
    INC H
    LD A, H
    AND 7
    JR NZ, done
    LD A, L
    ADD A, 32
    LD L, A
    JR C, done
    LD A, H
    SUB 8
    LD H, A
done:
    ENDM

    IF STACK = 0
; ---- 1: LDIR a line at a time ------------------------------------------------
copy_ldir:
    LD HL, BUFFER
    LD DE, SCREEN
    LD A, 192
ldir_line:
    PUSH AF
    PUSH DE
    LD BC, 24
    LDIR
    POP DE
    EX DE, HL
    NEXT_LINE
    EX DE, HL
    POP AF
    DEC A
    JR NZ, ldir_line
    RET

LDI24 MACRO
    REPT 24
    LDI
    ENDM
    ENDM

; ---- 2: 24 LDIs in a loop ----------------------------------------------------
copy_ldi_loop:
    LD HL, BUFFER
    LD DE, SCREEN
    LD A, 192
ldi_line:
    PUSH AF
    PUSH DE
    LDI24
    POP DE
    EX DE, HL
    NEXT_LINE
    EX DE, HL
    POP AF
    DEC A
    JR NZ, ldi_line
    RET

; address of screen line y
LINE_ADDRESS MACRO y
    LD DE, SCREEN + ((y AND 0xC0) SHL 5) + ((y AND 7) SHL 8) + ((y AND 0x38) SHL 2)
    ENDM

; ---- 3: the same, every line written out -------------------------------------
copy_ldi_unrolled:
    LD HL, BUFFER
y1 DEFL 0
    REPT 192
    LINE_ADDRESS y1
    LDI24
y1 DEFL y1 + 1
    ENDM
    RET

    ENDIF

    IF STACK
; ---- the stack (fastest, but an interrupt scribbles on the picture) -------
HALFLINE MACRO from, to
    LD SP, from
    POP BC
    POP DE
    POP HL
    EXX
    POP BC
    POP DE
    POP HL
    LD SP, to + 12
    PUSH HL
    PUSH DE
    PUSH BC
    EXX
    PUSH HL
    PUSH DE
    PUSH BC
    ENDM

copy_stack:
    EXX
    PUSH HL
    EXX
    LD (old_sp), SP
y2 DEFL 0
    REPT 192
line_at DEFL SCREEN + ((y2 AND 0xC0) SHL 5) + ((y2 AND 7) SHL 8) + ((y2 AND 0x38) SHL 2)
    HALFLINE BUFFER + y2 * 24, line_at
    HALFLINE BUFFER + y2 * 24 + 12, line_at + 12
y2 DEFL y2 + 1
    ENDM
    LD SP, (old_sp)
    EXX
    POP HL
    EXX
    RET

    ENDIF

    IF STACK = 0
; ---- 4: one character row written out, 24 times round a loop ------------------
copy_from_slow:
    LD HL, SLOW
    JR rows_from
copy_ldi_rows:
    LD HL, BUFFER
rows_from:
    LD DE, SCREEN
    LD IXH, 24
char_row:
    REPT 8
    LDI24
    LD A, E
    SUB 24
    LD E, A                  ; back to the left edge
    INC D                    ; and one pixel line down
    ENDM
    LD A, E
    ADD A, 32                ; next character row
    LD E, A
    JR C, next_third
    LD A, D
    SUB 8
    LD D, A
next_third:
    DEC IXH
    JP NZ, char_row
    RET

; ---- 5: draw the 2 new lines of a tiled map into the buffer ------------------
new_lines:
    LD DE, BUFFER
    LD C, 2                  ; lines
    LD IXL, 0                ; line inside the tile
new_line:
    LD HL, map_row
    LD B, 24
new_tile:
    PUSH HL
    LD L, (HL)               ; tile number
    LD H, 0
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    LD A, L
    ADD A, IXL
    LD L, A
    PUSH BC
    LD BC, tiles
    ADD HL, BC
    POP BC
    LD A, (HL)
    LD (DE), A
    POP HL
    INC HL
    INC DE
    DJNZ new_tile
    INC IXL
    DEC C
    JR NZ, new_line
    RET

; ---- 6: six masked 16x16 sprites, as the zx-editor used to export a frame ---
; two columns; each column is 16 rows of mask, byte, mask, byte
PLOT MACRO
    LD A, (DE)
    AND (HL)
    LD C, A
    INC DE
    LD A, (DE)
    OR C
    LD (HL), A
    INC DE
    ENDM

sprites_editor:
    LD B, 6
    LD HL, SCREEN + 0x0805
editor_sprite:
    PUSH BC
    PUSH HL
    LD DE, SPRITE
    CALL editor_column
    POP HL
    PUSH HL
    INC L
    CALL editor_column
    POP HL
    INC L
    INC L
    INC L
    POP BC
    DJNZ editor_sprite
    RET
editor_column:
    LD B, 16
editor_row:
    PLOT
    INC L
    PLOT
    DEC L
    NEXT_LINE
    DJNZ editor_row
    RET

; ---- 7: the same sprites stored as 16 rows of three mask, byte pairs ---------
sprites_from_slow:
    LD DE, SLOW + 0x1300
    JR compact_from
sprites_compact:
    LD DE, SPRITE
compact_from:
    LD (compact_data + 1), DE
    LD B, 6
    LD HL, SCREEN + 0x0805
compact_sprite:
    PUSH BC
    PUSH HL
compact_data:
    LD DE, SPRITE
    LD B, 16
compact_row:
    PLOT
    INC L
    PLOT
    INC L
    PLOT
    DEC L
    DEC L
    NEXT_LINE
    DJNZ compact_row
    POP HL
    INC L
    INC L
    INC L
    POP BC
    DJNZ compact_sprite
    RET

; ---- 8: one terrain frame: new lines, copy, sprites --------------------------
whole_frame:
    CALL new_lines
    CALL copy_ldi_rows
    JP sprites_editor

    ENDIF

old_sp:      DEFW 0
start:       DEFW 0
next_result: DEFW results
results:     DEFS 22
map_row:     DEFB 0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3
tiles:       DEFS 32, 0x55
code_end:

    END 0x8000
