    ORG 0x8000

SHIP_DELAY EQU 3         ; frames between steps

    LD A, 0x45           ; bright cyan on black
    LD (0x5C8D), A
    XOR A
    OUT (0xFE), A        ; black border
    CALL 0x0DAF
    LD A, 2
    CALL 0x1601
    LD HL, ship_sprite_udg_data
    LD (0x5C7B), HL
    CALL draw_ship

loop:
    LD B, SHIP_DELAY
wait:
    HALT
    DJNZ wait
    CALL read_input
    AND %00001111        ; only the directions for now
    JR Z, loop           ; nothing held: leave the picture alone
    LD (held), A
    CALL erase_ship
    CALL move_ship
    CALL draw_ship
    JR loop

move_ship:
    LD HL, ship_col
    LD A, (held)
    BIT 0, A             ; left
    JR Z, not_west
    LD A, (HL)
    OR A
    JR Z, not_west
    DEC (HL)
not_west:
    LD A, (held)
    BIT 1, A             ; right
    JR Z, not_east
    LD A, (HL)
    CP 30                ; the ship is two columns wide
    JR Z, not_east
    INC (HL)
not_east:
    LD HL, ship_row
    LD A, (held)
    BIT 2, A             ; up
    JR Z, not_north
    LD A, (HL)
    OR A
    JR Z, not_north
    DEC (HL)
not_north:
    LD A, (held)
    BIT 3, A             ; down
    RET Z
    LD A, (HL)
    CP 20                ; and two rows high
    RET Z
    INC (HL)
    RET

draw_ship:
    LD DE, ship_top
    CALL print_row
    LD DE, ship_bottom
    JR print_next_row
erase_ship:
    LD DE, blank
    CALL print_row
    LD DE, blank
    JR print_next_row

; print the two characters at DE at the ship's position
print_row:
    LD A, (ship_row)
    JR print_pair
; the same, one row lower
print_next_row:
    LD A, (ship_row)
    INC A
print_pair:
    LD B, A
    LD A, 22             ; AT
    RST 0x10
    LD A, B
    RST 0x10
    LD A, (ship_col)
    RST 0x10
    LD A, (DE)
    RST 0x10
    INC DE
    LD A, (DE)
    RST 0x10
    RET

ship_top:    DEFB 144, 145
ship_bottom: DEFB 146, 147
blank:       DEFB "  "
ship_row:    DEFB 18
ship_col:    DEFB 15
held:        DEFB 0

    INCLUDE "input.asm"
    INCLUDE "ship_data.asm"

    END 0x8000
