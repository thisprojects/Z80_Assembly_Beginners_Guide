    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

    LD C, 20             ; x of the first ship
    LD B, 8              ; 8 ships
ships:
    PUSH BC
    LD B, 96
    CALL draw_sprite
    POP BC
    LD A, C
    ADD A, 25            ; 3 bytes and 1 pixel further on
    LD C, A
    DJNZ ships
    RET

; an 8x8 sprite at any x.   in: B = y, C = x (0-248)    changes A, BC, DE, HL
draw_sprite:
    LD A, C
    AND 7                ; how far into the byte?
    LD (shift), A
    CALL scr_addr
    LD DE, ship
    LD B, 8
row:
    PUSH BC
    LD A, (shift)
    LD B, A
    LD C, 0              ; the spill
    LD A, (DE)
    INC B
    JR next_shift
one_shift:
    SRL A
    RR C
next_shift:
    DJNZ one_shift       ; B times, which may be none
    LD (HL), A
    INC L
    LD (HL), C
    DEC L
    INC DE
    CALL next_line
    POP BC
    DJNZ row
    RET

shift: DEFB 0

ship:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    INCLUDE "screen.asm"

    END 0x8000
