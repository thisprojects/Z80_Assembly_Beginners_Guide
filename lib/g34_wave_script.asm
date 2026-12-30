ALIENS     EQU 4
FORMATION  EQU 1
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

; delay, type, x
level:
    DEFB 50, 1, 32
    DEFB 25, 1, 64
    DEFB 75, 2, 120
    DEFB 25, 2, 80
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
