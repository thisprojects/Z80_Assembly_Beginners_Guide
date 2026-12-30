    ORG 0x8000

    LD A, 7
    LD E, %00111110
    CALL ay_write      ; tone on A
    LD A, 8
    LD E, 15
    CALL ay_write      ; volume
    LD HL, notes
    LD B, 8
next_note:
    PUSH BC
    LD E, (HL)           ; the low byte comes first
    INC HL
    LD A, 0
    CALL ay_write
    LD E, (HL)
    INC HL
    LD A, 1
    CALL ay_write
    LD B, 12             ; how long each note lasts
    CALL pause
    POP BC
    DJNZ next_note
    LD A, 8
    LD E, 0
    CALL ay_write      ; volume 0: silence
    RET

; wait for B frames, each a fiftieth of a second
pause:
    HALT
    DJNZ pause
    RET

notes: DEFW 424, 377, 336, 317, 283, 252, 224, 212   ; C D E F G A B C
    INCLUDE "ay.asm"

    END 0x8000
