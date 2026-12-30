ALIENS EQU 5

    ORG 0x8000

    CALL double_init
main:
    LD IX, aliens
    LD B, ALIENS
rub_out:
    PUSH BC
    CALL erase_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ rub_out
    LD IX, aliens
    LD B, ALIENS
update:
    PUSH BC
    CALL drift
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ update
    LD IX, aliens
    LD B, ALIENS
show:
    PUSH BC
    CALL show_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ show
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

aliens:
    DEFB 1, 24, 0, 0, 255, 0, 255, 24
    DEFB 1, 72, 70, 0, 255, 0, 255, 72
    DEFB 1, 120, 140, 0, 255, 0, 255, 120
    DEFB 1, 168, 35, 0, 255, 0, 255, 168
    DEFB 1, 216, 105, 0, 255, 0, 255, 216

    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"

    END 0x8000
