    ORG 0x8000

    CALL 0x0DAF            ; ROM: clear the screen
    LD A, 2
    CALL 0x1601            ; ROM: print to the upper screen

    LD HL, ship_udg
    LD (0x5C7B), HL
    LD B, 5              ; row
    LD C, 3              ; column
    CALL draw_udg
    LD B, 10
    LD C, 15
    CALL draw_udg
    LD B, 18
    LD C, 28
    CALL draw_udg
    RET

; in: B = row 0-21, C = column 0-31    changes A
draw_udg:
    LD A, 22             ; AT
    RST 0x10
    LD A, B
    RST 0x10
    LD A, C
    RST 0x10
    LD A, 144
    RST 0x10
    RET

ship_udg:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    END 0x8000
