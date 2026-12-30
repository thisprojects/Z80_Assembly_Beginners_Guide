    ORG 0x8000

    CALL music_init
main:
    HALT
    CALL music_tick      ; one frame of the tune
    CALL move_square
    JR main

    INCLUDE "square.asm"
    INCLUDE "theme_lib.asm"

    END 0x8000
