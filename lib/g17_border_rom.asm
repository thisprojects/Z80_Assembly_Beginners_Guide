    ORG 0x8000

    LD A, 4              ; 4 = green
    CALL 0x229B          ; ROM: set the border and remember it
    RET

    END 0x8000
