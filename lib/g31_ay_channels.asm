    ORG 0x8000

    LD HL, chord
    CALL send
    LD B, 100            ; two seconds
    CALL pause
    LD HL, quiet
    CALL send
    RET

; write a list of register, value pairs that ends with 255
send:
    LD A, (HL)
    CP 255
    RET Z
    INC HL
    LD E, (HL)
    INC HL
    CALL ay_write
    JR send

; wait for B frames, each a fiftieth of a second
pause:
    HALT
    DJNZ pause
    RET

chord:
    DEFB 0, 168, 1, 1    ; A plays C (424 = 1*256 + 168)
    DEFB 2, 80, 3, 1     ; B plays E (336)
    DEFB 4, 27, 5, 1     ; C plays G (283)
    DEFB 7, %00111000    ; tone on A, B and C
    DEFB 8, 12, 9, 12, 10, 12
    DEFB 255
quiet:
    DEFB 8, 0, 9, 0, 10, 0, 255
    INCLUDE "ay.asm"

    END 0x8000
