    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    LD HL, 0x4000        ; fill the screen with a chequered pattern
background:
    LD A, H
    RRA                  ; carry = odd line?
    LD A, 0xAA
    JR NC, even
    LD A, 0x55
even:
    LD (HL), A
    INC HL
    LD A, H
    CP 0x58
    JR NZ, background

    XOR A                ; frame 0
    LD B, 88
    LD C, 123
    CALL draw_masked
    RET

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

    INCLUDE "screen.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
