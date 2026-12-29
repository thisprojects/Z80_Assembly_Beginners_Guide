    ORG 0x8000

    CALL 0x0DAF            ; ROM: clear the screen
    LD C, 128            ; x
    LD B, 88             ; y, counted up from the bottom
    CALL 0x22E5            ; ROM: PLOT
    RET

    END 0x8000
