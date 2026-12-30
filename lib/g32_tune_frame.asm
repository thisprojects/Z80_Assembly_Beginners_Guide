    ORG 0x8000

    LD A, 7
    LD E, %00111110
    CALL ay_write        ; tone on A
    LD A, 8
    LD E, 12
    CALL ay_write        ; volume
main:
    HALT
    CALL tune_tick
    CALL move_square
    JR main

; one frame of the tune
tune_tick:
    LD HL, wait
    DEC (HL)
    RET NZ               ; this note has not finished
    LD HL, (place)
read:
    LD E, (HL)
    INC HL
    LD D, (HL)
    INC HL
    LD A, D
    OR E
    JR NZ, play
    LD HL, tune          ; the end: start again
    JR read
play:
    LD A, 0
    CALL ay_write
    LD A, 1
    LD E, D
    CALL ay_write
    LD A, (HL)
    LD (wait), A
    INC HL
    LD (place), HL
    RET

wait:  DEFB 1            ; frames left of this note
place: DEFW tune         ; the next note

tune:                    ; pitch, then how many frames it lasts
    ; A C E C
    DEFW 252
    DEFB 12
    DEFW 212
    DEFB 12
    DEFW 168
    DEFB 12
    DEFW 212
    DEFB 12
    ; F A C A
    DEFW 317
    DEFB 12
    DEFW 252
    DEFB 12
    DEFW 212
    DEFB 12
    DEFW 252
    DEFB 12
    ; G B D B
    DEFW 283
    DEFB 12
    DEFW 224
    DEFB 12
    DEFW 189
    DEFB 12
    DEFW 224
    DEFB 12
    ; E D C B
    DEFW 168
    DEFB 12
    DEFW 189
    DEFB 12
    DEFW 212
    DEFB 12
    DEFW 224
    DEFB 12
    DEFW 0               ; the end

    INCLUDE "ay.asm"
    INCLUDE "square.asm"

    END 0x8000
