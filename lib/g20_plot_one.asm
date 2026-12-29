    ORG 0x8000

    CALL 3503            ; ROM: clear the screen
    LD C, 128            ; x
    LD B, 88             ; y, counted up from the bottom
    CALL 8933            ; ROM: PLOT
    RET

    END 0x8000
