    ORG 0x8000

    CALL double_init
main:
    CALL erase_ship      ; rub out, on the hidden screen
    CALL erase_the_shot
    CALL read_input
    LD (held), A
    CALL move_ship
    LD IX, shot
    CALL move_shot
    LD A, (held)
    BIT 4, A             ; fire
    CALL NZ, fire
    CALL show_the_shot
    CALL draw_ship
    HALT
    CALL flip
    JR main

fire:
    LD IX, shot
    LD A, (IX+0)
    OR A
    RET NZ               ; already in use
    LD (IX+0), 1
    LD A, (ship+1)
    ADD A, 4             ; the middle of the ship
    LD (IX+1), A
    LD A, (ship+2)
    SUB 8                ; just above it
    LD (IX+2), A
    RET

; fly up, and switch off at the top    in: IX
move_shot:
    LD A, (IX+0)
    OR A
    RET Z
    LD A, (IX+2)
    SUB 4
    JR C, shot_gone
    LD (IX+2), A
    RET
shot_gone:
    LD (IX+0), 0
    RET

erase_the_shot:
    LD IX, shot
    JP erase_shot

show_the_shot:
    LD IX, shot
    JP show_shot

shot: DEFB 0, 0, 0, 0, 255, 0, 255, 0

    INCLUDE "player.asm"
    INCLUDE "bullet.asm"
    INCLUDE "input.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "bullet_sprite.asm"

    END 0x8000
