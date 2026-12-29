    ORG 0x8000

    LD HL, 0x5800        ; first square
    LD DE, 0x5801        ; the one after it
    LD BC, 767           ; squares still to copy to
    LD (HL), 0x08        ; blue paper
    LDIR                 ; each copy feeds the next
    RET

    END 0x8000
