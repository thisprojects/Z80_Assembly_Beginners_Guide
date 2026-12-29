    ORG 0x8000

    CALL 0x0DAF
    LD C, 0              ; x
line:
    PUSH BC              ; PLOT changes BC
    LD B, 88
    CALL 0x22E5
    POP BC
    INC C
    JR NZ, line          ; until x wraps from 255 to 0
    RET

    END 0x8000
