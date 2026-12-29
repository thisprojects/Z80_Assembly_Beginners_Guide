    ORG 0x8000

    CALL 0x0DAF          ; ROM: clear the screen
    LD A, 2
    CALL 0x1601          ; ROM: print to the upper screen
    LD HL, ship_udg
    LD (0x5C7B), HL      ; our UDG

    CALL draw_ship
loop:
    HALT
    CALL erase_ship
    LD BC, 0xDFFE        ; P O I U Y
    IN A, (C)
    BIT 1, A             ; O
    CALL Z, move_left
    LD BC, 0xDFFE
    IN A, (C)
    BIT 0, A             ; P
    CALL Z, move_right
    LD BC, 0xFBFE        ; Q W E R T
    IN A, (C)
    BIT 0, A             ; Q
    CALL Z, move_up
    LD BC, 0xFDFE        ; A S D F G
    IN A, (C)
    BIT 0, A             ; A
    CALL Z, move_down
    CALL draw_ship
    JR loop

move_left:
    LD HL, ship_col
    LD A, (HL)
    OR A
    RET Z                ; already at column 0
    DEC (HL)
    RET
move_right:
    LD HL, ship_col
    LD A, (HL)
    CP 31
    RET Z                ; already at column 31
    INC (HL)
    RET
move_up:
    LD HL, ship_row
    LD A, (HL)
    OR A
    RET Z
    DEC (HL)
    RET
move_down:
    LD HL, ship_row
    LD A, (HL)
    CP 21
    RET Z
    INC (HL)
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

ship_row: DEFB 10
ship_col: DEFB 15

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
