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

; one line down, and swing from side to side    in: IX
drift:
    INC (IX+2)
    LD A, (IX+2)
    CP 177
    JR C, swing
    LD (IX+2), 0
    XOR A
swing:
    RRA                  ; a new step every two lines
    AND 15               ; 16 steps, then round again
    LD E, A
    LD D, 0
    LD HL, wave
    ADD HL, DE
    LD A, (IX+7)         ; the middle of its path
    ADD A, (HL)
    LD (IX+1), A
    RET

wave: DEFB 0, 5, 9, 12, 13, 12, 9, 5, 0, -5, -9, -12, -13, -12, -9, -5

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
