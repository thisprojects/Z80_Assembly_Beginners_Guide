    ORG 0x8000

    CALL double_init
main:
    LD IX, alien
    CALL erase_alien
    CALL drift
    CALL show_alien
    HALT
    CALL flip
    JR main

; one line down, and back to the top    in: IX
drift:
    INC (IX+2)
    LD A, (IX+2)
    CP 177
    RET C
    LD (IX+2), 0
    RET

alien: DEFB 1, 120, 0, 0, 255, 0, 255, 0

    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"

    END 0x8000
