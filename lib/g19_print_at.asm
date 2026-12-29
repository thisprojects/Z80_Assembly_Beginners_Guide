    ORG 0x8000

    CALL 0x0DAF            ; ROM: clear the screen
    LD A, 2
    CALL 0x1601            ; ROM: print to the upper screen

    LD A, 22             ; 22 means AT: a row and a column follow
    RST 0x10
    LD A, 10             ; row
    RST 0x10
    LD A, 15             ; column
    RST 0x10
    LD A, '*'
    RST 0x10
    RET

    END 0x8000
