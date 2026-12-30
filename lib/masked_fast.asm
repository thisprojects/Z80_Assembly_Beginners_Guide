; masked.asm of Chapter 26, faster, from Chapter 32: include this one instead. The three
; bytes of a row are written out, not CALLed. Needs screen128.asm and fighter_sprite.asm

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
    LD A, (DE)           ; mask
    AND (HL)
    LD (HL), A
    INC DE
    LD A, (DE)           ; picture
    OR (HL)
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)           ; mask
    AND (HL)
    LD (HL), A
    INC DE
    LD A, (DE)           ; picture
    OR (HL)
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)           ; mask
    AND (HL)
    LD (HL), A
    INC DE
    LD A, (DE)           ; picture
    OR (HL)
    LD (HL), A
    INC DE
    DEC L
    DEC L
    CALL next_line
    DJNZ masked_row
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
