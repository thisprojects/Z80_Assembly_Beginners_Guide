    ORG 0x8000

    LD A, 0x0F           ; blue paper, white ink
    LD (0x5C8D), A        ; the ROM's permanent colours
    CALL 0x0DAF            ; ROM: clear the screen
    RET

    END 0x8000
