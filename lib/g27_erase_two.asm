    ORG 0x8000

    CALL double_init
loop:
    CALL old_place       ; HL = where this screen's old y is kept
    LD B, (HL)
    LD C, 120
    CALL erase_sprite

    LD A, (ship_y)
    ADD A, 4
    LD (ship_y), A
    LD B, A
    LD C, 120
    LD A, 0
    CALL draw_masked
    CALL old_place
    LD A, (ship_y)
    LD (HL), A           ; remember it for this screen

    HALT
    CALL flip
    LD A, (ship_y)
    CP 176
    JR C, loop

forever:
    HALT
    JR forever

; out: HL = the old y for the hidden screen    changes A
old_place:
    LD HL, old_y
    LD A, (screen_base)
    RLA                  ; carry set for 0xC0
    RET NC
    INC HL
    RET

ship_y: DEFB 0
old_y:  DEFB 0, 0        ; one for each screen

    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
