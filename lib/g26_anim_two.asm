    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

loop:
    HALT
    CALL position
    CALL erase_sprite
    LD A, (frame)
    XOR 1                ; 0 becomes 1, 1 becomes 0
    LD (frame), A
    CALL position
    LD A, (frame)
    CALL draw_masked
    JR loop

position:                ; B = y, C = x
    LD B, 120
    LD C, 123
    RET

frame: DEFB 0

    INCLUDE "masked.asm"
    INCLUDE "screen.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
