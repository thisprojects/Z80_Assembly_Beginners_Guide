; The player's ship as an object, from Chapter 29.
; Needs objects.asm, masked.asm and fighter_sprite.asm
erase_ship:
    LD IX, ship
    CALL take_old
    RET Z
    JP erase_sprite

; move 2 pixels in each direction that is held
move_ship:
    LD IX, ship
    LD A, (held)
    LD C, A
    LD A, (IX+1)         ; x
    BIT 0, C             ; left
    JR Z, not_west
    OR A
    JR Z, not_west
    SUB 2
not_west:
    BIT 1, C             ; right
    JR Z, not_east
    CP 232
    JR Z, not_east
    ADD A, 2
not_east:
    LD (IX+1), A
    LD A, (IX+2)         ; y
    BIT 2, C             ; up
    JR Z, not_north
    CP 16                ; leave room above for a bullet
    JR Z, not_north
    SUB 2
not_north:
    BIT 3, C             ; down
    JR Z, not_south
    CP 176
    JR Z, not_south
    ADD A, 2
not_south:
    LD (IX+2), A
    RET

draw_ship:
    LD IX, ship
    LD C, (IX+1)
    LD B, (IX+2)
    CALL remember
    LD A, 0              ; the level frame
    JP draw_masked

held: DEFB 0
ship: DEFB 1, 116, 160, 0, 255, 0, 255, 0
