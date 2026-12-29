    ORG 0x8000

    CALL 0x0DAF          ; ROM: clear the screen
    LD A, 2
    CALL 0x1601          ; ROM: print to the upper screen
    LD HL, ship_udg
    LD (0x5C7B), HL      ; our UDG

    CALL draw_ship
step:
    HALT
    CALL erase_ship
    LD HL, ship_col
    INC (HL)             ; move: change the number in memory
    CALL draw_ship
    LD A, (ship_col)
    CP 31
    JR NZ, step
    RET

draw_ship:
    CALL load_position
    JR draw_udg
erase_ship:
    CALL load_position
    JR erase_udg

; out: B = row, C = column    changes A
load_position:
    LD A, (ship_row)
    LD B, A
    LD A, (ship_col)
    LD C, A
    RET

ship_row: DEFB 20
ship_col: DEFB 0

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
