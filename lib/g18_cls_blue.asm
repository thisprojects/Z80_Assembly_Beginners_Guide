    ORG 0x8000

    LD A, 0x0F           ; blue paper, white ink
    LD (23693), A        ; the ROM's permanent colours
    CALL 3503            ; ROM: clear the screen
    RET

    END 0x8000
