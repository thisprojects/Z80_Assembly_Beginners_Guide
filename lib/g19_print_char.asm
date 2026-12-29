    ORG 0x8000

    CALL 3503            ; ROM: clear the screen
    LD A, 2
    CALL 5633            ; ROM: print to the upper screen

    LD A, 'A'
    RST 0x10             ; ROM: print the character in A
    RET

    END 0x8000
