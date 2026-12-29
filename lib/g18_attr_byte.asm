    ORG 0x8000

    LD A, 0x10           ; red paper, black ink
    LD (0x5800), A       ; the top left square
    RET

    END 0x8000
