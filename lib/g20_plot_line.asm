    ORG 0x8000

    CALL 3503
    LD C, 0              ; x
line:
    PUSH BC              ; PLOT changes BC
    LD B, 88
    CALL 8933
    POP BC
    INC C
    JR NZ, line          ; until x wraps from 255 to 0
    RET

    END 0x8000
