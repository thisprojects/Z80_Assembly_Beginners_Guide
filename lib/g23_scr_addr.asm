    ORG 0x8000

    CALL 0x0DAF
    LD B, 100            ; y
    LD C, 120            ; x
    CALL scr_addr
    LD DE, ship
    LD B, 8
draw:
    LD A, (DE)
    LD (HL), A
    INC DE
    CALL next_line
    DJNZ draw
    RET

; in: B = y (0-191), C = x (0-255)    out: HL = screen address    changes A
scr_addr:
    LD A, B
    AND 7                ; which line of the square: bits 0-2 of y
    OR 0x40              ; the screen starts at 0x4000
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

ship:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    END 0x8000
