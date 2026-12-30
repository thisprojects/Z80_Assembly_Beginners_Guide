ALIENS  EQU 4            ; how many can be on screen
WAVEGAP EQU 50           ; frames between arrivals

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

    CALL arrive          ; is it time for another?
    LD IX, aliens
    LD B, ALIENS
update:
    PUSH BC
    CALL fall
    CALL show_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ update
    HALT
    CALL flip
    JR main

; every WAVEGAP frames, wake a free alien
arrive:
    LD HL, timer
    DEC (HL)
    RET NZ
    LD (HL), WAVEGAP
    LD IX, aliens
    LD B, ALIENS
    LD DE, OBJECT
find:
    LD A, (IX+0)
    OR A
    JR Z, found
    ADD IX, DE
    DJNZ find
    RET                  ; all are busy
found:
    LD (IX+0), 1
    CALL random
    AND 127
    ADD A, 32
    LD (IX+1), A         ; somewhere across
    LD (IX+2), 0         ; at the top
    RET

; move the alien at IX down. At the bottom it is free again
fall:
    LD A, (IX+0)
    OR A
    RET Z
    INC (IX+2)
    LD A, (IX+2)
    CP 177
    RET C
    LD (IX+0), 0
    RET

timer:  DEFB 1
aliens: DEFS ALIENS * 8

    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"
    INCLUDE "random.asm"

    END 0x8000
