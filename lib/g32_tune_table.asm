    ORG 0x8000

    LD A, 7
    LD E, %00111110
    CALL ay_write        ; tone on A
    LD A, 8
    LD E, 12
    CALL ay_write        ; volume
    LD HL, tune
next_note:
    LD E, (HL)
    INC HL
    LD D, (HL)           ; DE = pitch
    INC HL
    LD A, D
    OR E
    JR Z, finished
    LD A, 0
    CALL ay_write        ; low byte
    LD A, 1
    LD E, D
    CALL ay_write        ; high byte
    LD B, (HL)           ; length
    INC HL
pause:
    HALT
    DJNZ pause
    JR next_note
finished:
    LD A, 8
    LD E, 0
    CALL ay_write
    RET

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

    END 0x8000
