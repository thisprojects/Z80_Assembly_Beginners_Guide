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
    RET NZ               ; one is already playing
    LD A, 15             ; its length in frames, 15 at most
    LD (sfx_time), A
    LD A, 1
    LD E, 0
    CALL ay_write        ; pitch, high byte
    LD A, 7
    LD E, %00111110      ; tone on A
    CALL ay_write
    RET

sfx_tick:
    LD A, (sfx_time)
    OR A
    RET Z                ; nothing playing
    DEC A
    LD (sfx_time), A
    LD E, A
    LD A, 8              ; volume = time left, so it fades out
    CALL ay_write
    LD A, E
    ADD A, A
    ADD A, A
    ADD A, A
    ADD A, A             ; time * 16
    CPL                  ; 255 - time * 16: the number grows, the pitch falls
    LD E, A
    LD A, 0
    CALL ay_write
    RET
    INCLUDE "ay.asm"

    END 0x8000
