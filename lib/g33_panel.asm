    ORG 0x8000

    CALL double_init
    CALL draw_panel      ; on one screen
    CALL flip
    CALL draw_panel      ; and on the other
main:
    CALL erase_ship
    CALL read_input
    LD (held), A
    CALL move_ship
    CALL clamp_ship
    CALL draw_ship
    CALL update_panel
    HALT
    CALL flip
    JR main

    INCLUDE "panel.asm"
    INCLUDE "font.asm"
    INCLUDE "player.asm"
    INCLUDE "objects.asm"
    INCLUDE "input.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
