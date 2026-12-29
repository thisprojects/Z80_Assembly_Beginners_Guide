    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

    LD B, 100
    LD C, 120
    CALL draw_sprite
    RET

; in: B = y, C = x (a multiple of 8)    changes A, B, DE, HL
draw_sprite:
    CALL scr_addr
    LD DE, ship
    LD B, 8
draw:
    LD A, (DE)
    LD (HL), A
    INC DE
    CALL next_line
    DJNZ draw
    RET

ship:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    INCLUDE "screen.asm"

    END 0x8000
