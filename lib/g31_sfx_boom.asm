    ORG 0x8000

main:
    HALT
    CALL move_square     ; the "game": it must not stop for the sound
    LD A, 0x7F
    IN A, (0xFE)         ; the row with SPACE
    BIT 0, A
    CALL Z, sfx_start    ; 0 = pressed
    CALL sfx_tick        ; one small step of the sound
    JR main

; a red square that crosses row 12, a square every 4 frames
move_square:
    LD HL, ticks
    INC (HL)
    LD A, (HL)
    AND 3
    RET NZ
    LD HL, (square)
    LD (HL), 0x38        ; white again
    INC L
    LD A, L
    CP 0xA0              ; past column 31?
    JR NZ, on_row
    LD L, 0x80
on_row:
    LD (HL), 0x10        ; red
    LD (square), HL
    RET

ticks:  DEFB 0
square: DEFW 0x5980      ; colour of row 12, column 0
sfx_time: DEFB 0         ; frames of sound left

sfx_start:
    LD A, (sfx_time)
    OR A
    RET NZ
    LD A, 30             ; its length in frames, 31 at most
    LD (sfx_time), A
    LD A, 7
    LD E, %00110111      ; noise on A
    CALL ay_write
    RET

sfx_tick:
    LD A, (sfx_time)
    OR A
    RET Z
    DEC A
    LD (sfx_time), A
    SRL A                ; half the time left: 14 down to 0
    LD E, A
    LD A, 8
    CALL ay_write
    LD A, (sfx_time)
    CPL
    AND 31               ; 31 - time: the noise gets deeper
    LD E, A
    LD A, 6
    CALL ay_write
    RET
    INCLUDE "ay.asm"

    END 0x8000
