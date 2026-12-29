    ORG 0x8000

    CALL 0x0DAF            ; ROM: clear the screen
    LD A, 2
    CALL 0x1601            ; ROM: print to the upper screen

    LD HL, ship_udg
    LD (0x5C7B), HL       ; tell the ROM where the UDGs are
    LD A, 144            ; the first UDG
    RST 0x10
    RET

ship_udg:
    DEFB %00011000
    DEFB %00011000
    DEFB %00111100
    DEFB %01111110
    DEFB %11011011
    DEFB %11111111
    DEFB %01100110
    DEFB %01000010

    END 0x8000
