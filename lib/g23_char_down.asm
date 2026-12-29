    ORG 0x8000

    CALL 0x0DAF
    LD HL, 0x4000
    LD DE, ship
    LD B, 8              ; 8 lines
line:
    LD A, (DE)
    LD (HL), A
    INC DE
    INC H                ; one pixel line down
    DJNZ line
    RET

ship:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    END 0x8000
