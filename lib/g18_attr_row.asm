    ORG 0x8000

    LD HL, 0x5800        ; first square of the top row
    LD B, 32             ; squares in a row
row:
    LD (HL), 0x20        ; green paper
    INC HL
    DJNZ row
    RET

    END 0x8000
