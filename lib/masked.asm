; Masked sprites at any x, from Chapter 26. Needs screen.asm and fighter_sprite.asm

; draw a masked frame at any x.   in: A = frame, B = y, C = x (0-232)    changes A, B, DE, HL
draw_masked:
    ADD A, A
    ADD A, A
    ADD A, A
    ADD A, A             ; each frame has a table of 16 bytes
    LD E, A
    LD A, C
    AND 7
    ADD A, A
    ADD A, E
    LD E, A
    LD D, 0
    LD HL, fighter_frame0_shifts
    ADD HL, DE
    LD E, (HL)
    INC HL
    LD D, (HL)           ; DE = this frame, shifted to suit x
    CALL scr_addr
    LD B, 16
masked_row:
    CALL masked_byte
    INC L
    CALL masked_byte
    INC L
    CALL masked_byte
    DEC L
    DEC L
    CALL next_line
    DJNZ masked_row
    RET

; the editor's data is pairs: mask, then picture
masked_byte:
    LD A, (DE)           ; mask
    AND (HL)
    INC DE
    PUSH BC
    LD C, A
    LD A, (DE)           ; picture
    OR C
    LD (HL), A
    POP BC
    INC DE
    RET

; in: B = y, C = x    changes A, B, HL
erase_sprite:
    CALL scr_addr
    LD B, 16
erase3:
    LD (HL), 0
    INC L
    LD (HL), 0
    INC L
    LD (HL), 0
    DEC L
    DEC L
    CALL next_line
    DJNZ erase3
    RET
