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
    CALL read_input
    LD (held), A
    BIT 0, A
    CALL NZ, move_left
    LD A, (held)
    BIT 1, A
    CALL NZ, move_right
    LD A, (held)
    BIT 2, A
    CALL NZ, move_up
    LD A, (held)
    BIT 3, A
    CALL NZ, move_down
    LD A, (held)
    AND %00010000        ; fire?
    LD A, 0
    JR Z, border
    LD A, 2              ; red while fire is held
border:
    OUT (0xFE), A
    CALL draw_ship
    JR loop

; out: A = keys and joystick together, bits as for read_keys
read_input:
    CALL read_keys       ; E = keys
    IN A, (31)           ; Kempston: bits right, left, down, up, fire; 1 = pressed
    CP 32
    JR NC, no_joystick   ; bits 5 to 7 set: nothing is plugged in
    BIT 1, A
    JR Z, joy_right
    SET 0, E             ; left
joy_right:
    BIT 0, A
    JR Z, joy_up
    SET 1, E             ; right
joy_up:
    BIT 3, A
    JR Z, joy_down
    SET 2, E             ; up
joy_down:
    BIT 2, A
    JR Z, joy_fire
    SET 3, E             ; down
joy_fire:
    BIT 4, A
    JR Z, no_joystick
    SET 4, E             ; fire
no_joystick:
    LD A, E
    RET

; out: A = what is held. Bit 0 left, 1 right, 2 up, 3 down, 4 fire; 1 = pressed
; changes BC and E
read_keys:
    LD E, 0
    LD BC, 0xDFFE        ; P O I U Y
    IN A, (C)
    BIT 1, A             ; O
    JR NZ, not_left
    SET 0, E
not_left:
    BIT 0, A             ; P
    JR NZ, not_right
    SET 1, E
not_right:
    LD BC, 0xFBFE        ; Q W E R T
    IN A, (C)
    BIT 0, A             ; Q
    JR NZ, not_up
    SET 2, E
not_up:
    LD BC, 0xFDFE        ; A S D F G
    IN A, (C)
    BIT 0, A             ; A
    JR NZ, not_down
    SET 3, E
not_down:
    LD BC, 0x7FFE        ; SPACE SYMBOL M N B
    IN A, (C)
    BIT 0, A             ; SPACE
    JR NZ, not_fire
    SET 4, E
not_fire:
    LD A, E
    RET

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
held:     DEFB 0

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
