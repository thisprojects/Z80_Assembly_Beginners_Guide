    ORG 0x8000

    CALL double_init
loop:
    LD A, (old_y)        ; where we drew last time
    LD B, A
    LD C, 120
    CALL erase_sprite

    LD A, (ship_y)
    ADD A, 4
    LD (ship_y), A
    LD B, A
    LD C, 120
    LD A, 0
    CALL draw_masked
    LD A, (ship_y)
    LD (old_y), A

    HALT
    CALL flip
    LD A, (ship_y)
    CP 176
    JR C, loop

forever:
    HALT
    JR forever

ship_y: DEFB 0
old_y:  DEFB 0

    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
