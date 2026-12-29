    ORG 0x8000

    LD A, 0x07           ; black paper, white ink
    LD (23693), A
    CALL 3503            ; ROM: clear the screen
    LD A, 2
    CALL 5633            ; ROM: print to the upper screen

    LD A, 16             ; 16 means INK: a colour follows
    RST 0x10
    LD A, 6              ; yellow
    RST 0x10
    LD A, '*'
    RST 0x10
    RET

    END 0x8000
