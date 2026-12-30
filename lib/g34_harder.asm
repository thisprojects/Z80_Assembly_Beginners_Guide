ALIENS     EQU 5
FORMATION  EQU 3
FIRSTSPEED EQU 1
TOPSPEED   EQU 3

    ORG 0x8000

    CALL double_init
    CALL start_waves
main:
    CALL erase_enemies
    CALL wave_tick
    CALL move_enemies
    CALL show_enemies
    LD A, (speed)
    OUT (254), A         ; 1 blue, 2 red, 3 magenta
    HALT
    CALL flip
    JR main

aliens: DEFS ALIENS * 8

    INCLUDE "waves.asm"
    INCLUDE "level.asm"
    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"

    END 0x8000
