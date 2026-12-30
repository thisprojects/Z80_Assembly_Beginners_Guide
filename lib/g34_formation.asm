ALIENS     EQU 5
FORMATION  EQU 5
FIRSTSPEED EQU 1
TOPSPEED   EQU 1

    ORG 0x8000

    CALL double_init
    CALL start_waves
main:
    CALL erase_enemies
    CALL wave_tick
    CALL move_enemies
    CALL show_enemies
    HALT
    CALL flip
    JR main

level:
    DEFB 30, 129, 40     ; a formation of straight ones
    DEFB 200, 130, 40    ; then of weaving ones
    DEFB 200, 0, 0       ; a pause
    DEFB 0

aliens: DEFS ALIENS * 8

    INCLUDE "waves.asm"
    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"

    END 0x8000
