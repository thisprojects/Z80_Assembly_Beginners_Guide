BANKM EQU 0x5B5C

    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    LD A, 7
    CALL set_bank        ; bank 7 is the second screen
    LD HL, 0x4000        ; copy the cleared screen to the hidden one
    LD DE, 0xC000
    LD BC, 6912          ; pixels and colours
    LDIR
    LD A, 2
    CALL 0x1601
    LD HL, message
print:
    LD A, (HL)
    OR A
    JR Z, printed
    RST 0x10
    INC HL
    JR print
printed:
    LD HL, 0xC88F        ; the middle of the second screen
    CALL square          ; nothing to see yet
    LD B, 100
wait:
    HALT
    DJNZ wait

    LD A, (BANKM)
    OR 8                 ; bit 3: show the screen in bank 7
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A

forever:
    HALT
    JR forever

message: DEFB "THE FIRST SCREEN", 0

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
