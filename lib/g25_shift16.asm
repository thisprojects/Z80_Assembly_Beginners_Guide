    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

    LD C, 10             ; x of the first ship
    LD B, 8
ships:
    PUSH BC
    LD B, 88
    CALL draw_sprite
    POP BC
    LD A, C
    ADD A, 27
    LD C, A
    DJNZ ships
    RET

; a 16x16 sprite at any x.   in: B = y, C = x (0-240)    changes A, BC, DE, HL
draw_sprite:
    LD A, C
    AND 7
    LD (shift), A
    CALL scr_addr
    LD (address), HL
    LD DE, ship
    LD A, 16
rows:
    LD (count), A
    LD A, (shift)
    LD B, A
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
    LD A, H              ; the three bytes are now H, L and C
    LD B, L
    LD HL, (address)
    LD (HL), A
    INC L
    LD (HL), B
    INC L
    LD (HL), C
    DEC L
    DEC L
    CALL next_line
    LD (address), HL
    LD A, (count)
    DEC A
    JR NZ, rows
    RET

shift:   DEFB 0
count:   DEFB 0
address: DEFW 0

ship:            ; 16 rows of 2 bytes
    DEFB 0x01, 0x80, 0x01, 0x80, 0x03, 0xC0, 0x02, 0x40
    DEFB 0x06, 0x60, 0x07, 0xE0, 0x0F, 0xF0, 0x1B, 0xD8
    DEFB 0x3B, 0xDC, 0x7B, 0xDE, 0xFF, 0xFF, 0xFD, 0xBF
    DEFB 0xCF, 0xF3, 0x86, 0x61, 0x04, 0x20, 0x0A, 0x50

    INCLUDE "screen.asm"

    END 0x8000
