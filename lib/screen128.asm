; Two screens, from Chapter 27. Use instead of screen.asm
BANKM EQU 0x5B5C          ; a copy of the last value sent to port 0x7FFD

; the high byte of the hidden screen's address: 0x40 or 0xC0
screen_base: DEFB 0xC0

; clear both screens, and leave bank 7 paged in    changes A, BC, DE, HL
double_init:
    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    LD A, 7
    CALL set_bank
    LD HL, 0x4000        ; copy the cleared screen to the hidden one
    LD DE, 0xC000
    LD BC, 6912          ; pixels and colours
    LDIR
    RET

; show what was drawn, and draw on the other screen from now on    changes A, BC
flip:
    LD A, (BANKM)
    XOR 8                ; bit 3: which screen is shown
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A
    LD A, (screen_base)
    XOR 0x80             ; 0x40 <-> 0xC0
    LD (screen_base), A
    RET

; page RAM bank A (0-7) in at 0xC000    changes A, E, BC
set_bank:
    DI                   ; keep the copy and the port in step
    LD E, A
    LD A, (BANKM)
    AND 0xF8             ; keep the other bits
    OR E
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A
    EI
    RET

; move HL down one pixel line    changes A
next_line:
    INC H
    LD A, H
    AND 7
    RET NZ               ; still in the same character square
    LD A, L
    ADD A, 32            ; the next character row
    LD L, A
    RET C                ; we are now in the next third
    LD A, H
    SUB 8                ; same third: undo the carry into H
    LD H, A
    RET

; in: B = y (0-191), C = x (0-255)    out: HL = address on the hidden screen    changes A
scr_addr:
    LD A, B
    AND 7                ; which line of the square: bits 0-2 of y
    LD HL, screen_base
    OR (HL)              ; 0x40 or 0xC0: whichever screen is hidden
    LD H, A
    LD A, B
    RRA
    RRA
    RRA
    AND 0x18             ; which third: bits 6-7 of y
    OR H
    LD H, A
    LD A, B
    RLA
    RLA
    AND 0xE0             ; which character row in the third: bits 3-5 of y
    LD L, A
    LD A, C
    RRA
    RRA
    RRA
    AND 0x1F             ; which column: x / 8
    OR L
    LD L, A
    RET
