BANKM EQU 0x5B5C

    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    LD A, 7
    CALL set_bank
    LD HL, 0x4000        ; copy the cleared screen to the hidden one
    LD DE, 0xC000
    LD BC, 6912          ; pixels and colours
    LDIR
    LD HL, 0x4884        ; a square on the left of the first screen
    CALL square
    LD HL, 0xC89B        ; and on the right of the second
    CALL square

loop:
    LD B, 50             ; one second
wait:
    HALT
    DJNZ wait
    CALL flip
    JR loop

; show the other screen    changes A, BC
flip:
    LD A, (BANKM)
    XOR 8
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A
    RET

; fill one character square    in: HL = its top line    changes A, B, H
square:
    LD B, 8
square_line:
    LD (HL), 0xFF
    INC H
    DJNZ square_line
    RET

; page RAM bank A (0-7) in at 0xC000    changes A, E, BC
set_bank:
    DI                   ; keep the copy and the port in step
    LD E, A
    LD A, (BANKM)
    AND 0xF8             ; keep the other bits
    OR E
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A
    EI
    RET

    END 0x8000
