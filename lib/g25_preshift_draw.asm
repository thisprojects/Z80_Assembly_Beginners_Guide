    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    CALL make_copies

loop:
    HALT
    CALL position
    CALL erase_sprite
    CALL move_ship
    CALL position
    CALL draw_sprite
    JR loop

; draw the ship at any x, using the copy that is already shifted
; in: B = y, C = x (0-232)    changes A, B, DE, HL
draw_sprite:
    LD A, C
    AND 7
    ADD A, A             ; a table of words
    LD E, A
    LD D, 0
    LD HL, shift_table
    ADD HL, DE
    LD E, (HL)
    INC HL
    LD D, (HL)           ; DE = the right copy
    JP draw_copy

; copy 16 rows of 3 bytes to the screen.  in: DE = data, B = y, C = x    changes A, B, DE, HL
draw_copy:
    CALL scr_addr
    LD B, 16
copy3:
    LD A, (DE)
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)
    LD (HL), A
    INC DE
    DEC L
    DEC L
    CALL next_line
    DJNZ copy3
    RET

; in: B = y, C = x    changes A, B, HL
erase_sprite:
    CALL scr_addr
    LD B, 16
erase3:
    LD (HL), 0
    INC L
    LD (HL), 0
    INC L
    LD (HL), 0
    DEC L
    DEC L
    CALL next_line
    DJNZ erase3
    RET

; bounce ship_x between 0 and 232
move_ship:
    LD A, (ship_x)
    LD HL, dx
    ADD A, (HL)
    LD (ship_x), A
    OR A
    JR Z, turn
    CP 232
    RET NZ
turn:
    LD A, (HL)
    NEG
    LD (HL), A
    RET

; out: B = y, C = x    changes A
position:
    LD A, (ship_x)
    LD C, A
    LD B, 96
    RET

ship_x: DEFB 20
dx:     DEFB 1

; make the 8 shifted copies of the ship, 48 bytes each
make_copies:
    LD IX, copies
    LD B, 0              ; shift 0 first
make:
    PUSH BC
    CALL copy_shifted
    POP BC
    INC B
    LD A, B
    CP 8
    JR NZ, make
    RET

; write one copy, shifted B pixels, at IX
copy_shifted:
    LD DE, ship
    LD A, 16
copy_row:
    PUSH AF
    PUSH BC
    LD A, (DE)           ; left half
    LD H, A
    INC DE
    LD A, (DE)           ; right half
    LD L, A
    INC DE
    LD C, 0              ; the spill
    INC B
    JR next_shift
one_shift:
    SRL H
    RR L
    RR C                 ; third byte
next_shift:
    DJNZ one_shift
    LD (IX+0), H
    LD (IX+1), L
    LD (IX+2), C
    INC IX
    INC IX
    INC IX
    POP BC
    POP AF
    DEC A
    JR NZ, copy_row
    RET

ship:            ; 16 rows of 2 bytes
    DEFB 0x01, 0x80, 0x01, 0x80, 0x03, 0xC0, 0x02, 0x40
    DEFB 0x06, 0x60, 0x07, 0xE0, 0x0F, 0xF0, 0x1B, 0xD8
    DEFB 0x3B, 0xDC, 0x7B, 0xDE, 0xFF, 0xFF, 0xFD, 0xBF
    DEFB 0xCF, 0xF3, 0x86, 0x61, 0x04, 0x20, 0x0A, 0x50

    INCLUDE "screen.asm"

shift_table:
    DEFW copies + 0
    DEFW copies + 48
    DEFW copies + 96
    DEFW copies + 144
    DEFW copies + 192
    DEFW copies + 240
    DEFW copies + 288
    DEFW copies + 336

copies:                  ; 384 bytes

    END 0x8000
