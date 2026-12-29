    ORG 0x8000

BORDER_PORT EQU 0xFE

next:
    LD A, (colour)
    INC A
    AND 7
    LD (colour), A
    OUT (BORDER_PORT), A
    LD B, 50             ; 50 frames is about 1 second
wait:
    HALT
    DJNZ wait
    JR next

colour:  DEFB 0

    END 0x8000
