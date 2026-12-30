    ORG 0x8000

    CALL double_init
main:
    CALL erase_ship      ; rub out, on the hidden screen
    LD IX, alien
    CALL erase_alien
    CALL read_input
    LD (held), A
    CALL move_ship
    LD IX, alien
    CALL home
    LD IX, alien
    CALL show_alien
    CALL draw_ship
    HALT
    CALL flip
    JR main

; one line down, and one pixel towards the ship    in: IX
home:
    INC (IX+2)
    LD A, (IX+2)
    CP 177
    JR C, steer
    LD (IX+2), 0
steer:
    LD A, (ship+1)       ; the ship's x
    CP (IX+1)
    RET Z                ; already level with it
    JR C, go_left
    INC (IX+1)
    RET
go_left:
    DEC (IX+1)
    RET

alien: DEFB 1, 20, 0, 0, 255, 0, 255, 0

    INCLUDE "player.asm"
    INCLUDE "alien.asm"
    INCLUDE "input.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"

    END 0x8000
