; An 8x8 bullet at any x, from Chapter 29.
; Needs objects.asm, screen128.asm and bullet_sprite.asm

; in: B = y, C = x    changes A, B, DE, HL
draw_bullet:
    LD A, C
    AND 7
    ADD A, A
    LD E, A
    LD D, 0
    LD HL, bullet_frame0_shifts
    ADD HL, DE
    LD E, (HL)
    INC HL
    LD D, (HL)           ; DE = the copy shifted to suit x
    CALL scr_addr
    LD B, 8
bullet_row:
    LD A, (DE)
    OR (HL)
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)
    OR (HL)
    LD (HL), A
    INC DE
    DEC L
    CALL next_line
    DJNZ bullet_row
    RET

; in: B = y, C = x    changes A, B, HL
erase_bullet:
    CALL scr_addr
    LD B, 8
erase2:
    LD (HL), 0
    INC L
    LD (HL), 0
    DEC L
    CALL next_line
    DJNZ erase2
    RET

; rub out, or draw, the bullet object at IX
erase_shot:
    CALL take_old
    RET Z
    JP erase_bullet

show_shot:
    LD A, (IX+0)
    OR A
    RET Z                ; not in use
    LD C, (IX+1)
    LD B, (IX+2)
    CALL remember
    JP draw_bullet
