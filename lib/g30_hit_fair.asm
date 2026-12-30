HITBOX EQU 10                ; smaller than the 16x16 pictures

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

; out: A = border colour
touching:
    LD A, (ship+1)
    LD C, A
    LD A, (ship+2)
    LD B, A              ; B = y, C = x of the ship
    LD A, (alien+1)
    LD E, A
    LD A, (alien+2)
    LD D, A              ; D = y, E = x of the alien
    CALL hit_box
    LD A, 2
    RET C
    XOR A
    RET

; do two boxes overlap?  in: B, C and D, E    out: carry set if so    changes A
hit_box:
    LD A, C
    SUB E                ; how far apart across, either way
    ADD A, HITBOX-1         ; now 0 to 2*HITBOX-2 if near enough
    CP 2*HITBOX-1
    RET NC
    LD A, B
    SUB D
    ADD A, HITBOX-1
    CP 2*HITBOX-1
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
