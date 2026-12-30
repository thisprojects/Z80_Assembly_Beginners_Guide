CHANNEL EQU 2            ; 0 = A, 1 = B, 2 = C

    ORG 0x8000

    CALL music_init
main:
    HALT
    CALL music_tick
    CALL move_square
    LD A, 0x7F
    IN A, (0xFE)         ; the row with SPACE
    BIT 0, A
    CALL Z, sfx_start
    CALL sfx_tick
    JR main

sfx_start:
    LD A, (sfx_time)
    OR A
    RET NZ               ; one is already playing
    LD A, 30
    LD (sfx_time), A
    LD A, CHANNEL
    CALL music_lend      ; the channel is ours until we give it back
    LD A, CHANNEL
    LD E, 2              ; we want noise on it
    CALL music_sfx_mixer
    RET

; the explosion of Chapter 31, on the borrowed channel
sfx_tick:
    LD A, (sfx_time)
    OR A
    RET Z
    DEC A
    LD (sfx_time), A
    JR Z, give_back
    SRL A
    LD E, A
    LD A, 8 + CHANNEL    ; its volume
    CALL music_ay_write
    LD A, (sfx_time)
    CPL
    AND 31
    LD E, A
    LD A, 6              ; noise pitch
    CALL music_ay_write
    RET
give_back:
    LD A, CHANNEL
    CALL music_return
    RET

sfx_time: DEFB 0         ; frames of sound left

    INCLUDE "square.asm"
    INCLUDE "theme_lib.asm"

    END 0x8000
