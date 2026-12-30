    ORG 0x8000

    CALL double_init
main:
    CALL erase_ship
    LD IX, alien
    CALL erase_alien
    CALL read_input
    LD (held), A
    CALL move_ship
    CALL touching        ; A = 2 (red) or 0 (black)
    OUT (254), A         ; the border
    LD IX, alien
    CALL show_alien
    CALL draw_ship
    HALT
    CALL flip
    JR main

; is the middle of the ship inside the alien's box?    out: A = border colour
touching:
    LD A, (ship+1)
    ADD A, 8             ; the middle of the ship, across
    LD HL, alien+1
    SUB (HL)             ; how far right of the box's left edge
    CP 16                ; a point to the left wraps round to a big number
    JR NC, miss
    LD A, (ship+2)
    ADD A, 8             ; and down
    LD HL, alien+2
    SUB (HL)
    CP 16
    JR NC, miss
    LD A, 2
    RET
miss:
    XOR A
    RET

alien: DEFB 1, 120, 80, 0, 255, 0, 255, 0

    INCLUDE "player.asm"
    INCLUDE "alien.asm"
    INCLUDE "input.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"

    END 0x8000
