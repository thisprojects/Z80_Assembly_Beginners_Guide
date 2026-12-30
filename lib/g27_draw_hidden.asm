    ORG 0x8000

    CALL double_init
    LD C, 8              ; x
next_ship:
    LD B, 88             ; y
    LD A, 0              ; frame
    CALL draw_masked     ; onto the hidden screen
    HALT
    PUSH BC              ; flip changes BC
    CALL flip            ; now it can be seen
    LD B, 25
wait:
    HALT
    DJNZ wait
    POP BC
    LD A, C
    ADD A, 30
    LD C, A
    CP 248               ; eight ships drawn?
    JR NZ, next_ship

forever:
    HALT
    JR forever

    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
