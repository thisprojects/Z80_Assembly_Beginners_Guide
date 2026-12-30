    ORG 0x8000

    CALL 0x0DAF          ; clear the screen
    LD A, 2
    CALL 0x1601          ; print to it
    LD BC, (score)
    CALL 6683            ; the ROM prints BC, up to 9999
    RET

score: DEFW 1250

    END 0x8000
