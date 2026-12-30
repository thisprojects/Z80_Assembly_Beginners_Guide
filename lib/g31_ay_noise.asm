    ORG 0x8000

    LD A, 6
    LD E, 16
    CALL ay_write      ; noise pitch, 0 to 31
    LD A, 7
    LD E, %00110111
    CALL ay_write      ; mixer: noise on A
    LD A, 8
    LD E, 15
    CALL ay_write      ; volume
    LD B, 50
    CALL pause
    LD A, 8
    LD E, 0
    CALL ay_write      ; volume 0: silence
    RET

; wait for B frames, each a fiftieth of a second
pause:
    HALT
    DJNZ pause
    RET
    INCLUDE "ay.asm"

    END 0x8000
