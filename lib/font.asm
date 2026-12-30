; Text without the ROM, from Chapter 33. Needs screen128.asm and comet.chr
; comet.chr holds 96 characters, 8 bytes each, starting with the space

; draw character A in row B, column C of the hidden screen    changes A, DE, HL
draw_char:
    PUSH BC
    LD L, A
    LD H, 0
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL           ; 8 bytes a character
    LD DE, font - 32 * 8
    ADD HL, DE
    EX DE, HL            ; DE = its picture
    LD A, B
    AND 0x18             ; which third of the screen
    LD HL, screen_base
    OR (HL)
    LD H, A
    LD A, B
    AND 7                ; which row in the third
    RRCA
    RRCA
    RRCA                 ; * 32
    OR C
    LD L, A
    LD B, 8
char_line:
    LD A, (DE)
    LD (HL), A
    INC DE
    INC H                ; the next line down, inside one square
    DJNZ char_line
    POP BC
    RET

; draw the text at HL, which ends with 0, from row B, column C    changes A, C, DE, HL
draw_text:
    LD A, (HL)
    OR A
    RET Z
    PUSH HL
    CALL draw_char
    POP HL
    INC HL
    INC C
    JR draw_text

font:
    INCBIN "comet.chr"
