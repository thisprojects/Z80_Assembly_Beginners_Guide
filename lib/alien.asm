; A 16x16 masked alien, from Chapter 29.
; Needs objects.asm, masked.asm, screen128.asm and alien_sprite.asm

; in: B = y, C = x    changes A, B, DE, HL
draw_alien:
    LD A, C
    AND 7
    ADD A, A
    LD E, A
    LD D, 0
    LD HL, alien_frame0_shifts
    ADD HL, DE
    LD E, (HL)
    INC HL
    LD D, (HL)
    CALL scr_addr
    LD B, 16
    JP masked_row        ; the row loop in masked.asm does the rest

; rub out, or draw, the alien object at IX
erase_alien:
    CALL take_old
    RET Z
    JP erase_sprite

show_alien:
    LD A, (IX+0)
    OR A
    RET Z
    LD C, (IX+1)
    LD B, (IX+2)
    CALL remember
    JP draw_alien
