    ORG 0x8000

    CALL 0x0DAF            ; ROM: clear the screen
    LD A, 2
    CALL 0x1601            ; ROM: print to the upper screen

    LD HL, ship_udgs
    LD (0x5C7B), HL
    LD B, 10             ; row
    LD C, 15             ; column
    LD E, 144            ; top left
    CALL udg_at
    INC C
    LD E, 145            ; top right
    CALL udg_at
    INC B
    DEC C
    LD E, 146            ; bottom left
    CALL udg_at
    INC C
    LD E, 147            ; bottom right
    CALL udg_at
    RET

; in: B = row, C = column, E = character    changes A
udg_at:
    LD A, 22             ; AT
    RST 0x10
    LD A, B
    RST 0x10
    LD A, C
    RST 0x10
    LD A, E
    RST 0x10
    RET

ship_udgs:
    DEFB 0x01, 0x01, 0x03, 0x02, 0x06, 0x07, 0x0F, 0x1B    ; top left
    DEFB 0x80, 0x80, 0xC0, 0x40, 0x60, 0xE0, 0xF0, 0xD8    ; top right
    DEFB 0x3B, 0x7B, 0xFF, 0xFD, 0xCF, 0x86, 0x04, 0x0A    ; bottom left
    DEFB 0xDC, 0xDE, 0xFF, 0xBF, 0xF3, 0x61, 0x20, 0x50    ; bottom right

    END 0x8000
