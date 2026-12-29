    ORG 0x8000

    CALL 0x0DAF          ; ROM: clear the screen
    LD A, 2
    CALL 0x1601          ; ROM: print to the upper screen
    LD HL, ship_udg
    LD (0x5C7B), HL      ; our UDG

    LD B, 10
    LD C, 0
    CALL draw_udg
step:
    CALL erase_udg       ; rub out the old one
    INC C
    CALL draw_udg        ; draw the new one
    LD A, C
    CP 31
    JR NZ, step
    RET

; in: B = row, C = column    changes A and E
draw_udg:
    LD E, 144            ; the ship
    JR put_at
erase_udg:
    LD E, ' '            ; a space rubs it out
put_at:
    LD A, 22             ; AT
    RST 0x10
    LD A, B
    RST 0x10
    LD A, C
    RST 0x10
    LD A, E
    RST 0x10
    RET

ship_udg:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    END 0x8000
