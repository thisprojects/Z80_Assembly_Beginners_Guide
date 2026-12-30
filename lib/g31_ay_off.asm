    ORG 0x8000

    LD A, 0
    LD E, 252
    CALL ay_write      ; channel A pitch, low byte
    LD A, 1
    LD E, 0
    CALL ay_write      ; pitch, high byte
    LD A, 7
    LD E, %00111110
    CALL ay_write      ; mixer: tone on A
    LD A, 8
    LD E, 15
    CALL ay_write      ; volume
    LD B, 50             ; one second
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
