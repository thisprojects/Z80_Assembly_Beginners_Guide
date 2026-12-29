    ORG 0x8000

    LD A, %01000110      ; bright, black paper, yellow ink
    LD (0x5800), A
    LD A, %01110000      ; bright, yellow paper, black ink
    LD (0x5801), A
    LD A, %10000111      ; flashing, black paper, white ink
    LD (0x5802), A
    RET

    END 0x8000
