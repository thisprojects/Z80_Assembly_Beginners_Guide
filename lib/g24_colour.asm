    ORG 0x8000

SHIP_Y EQU 96

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

    LD HL, 0x4880        ; a stripe half way down the middle third
    LD B, 32
stripe:
    LD (HL), 0xFF
    INC L
    DJNZ stripe
    LD HL, 0x5980        ; colour its row of squares yellow
    LD B, 32
yellow:
    LD (HL), 0x46
    INC L
    DJNZ yellow

    LD B, SHIP_Y
    LD C, 120            ; x
    CALL draw_sprite
    LD B, SHIP_Y         ; draw_sprite counted B down to 0
    CALL colour_sprite
    RET

; colour the 2 x 2 squares under the sprite    changes A, DE, HL
colour_sprite:
    CALL attr_addr
    LD (HL), 0x45        ; bright cyan
    INC HL
    LD (HL), 0x45
    LD DE, 31
    ADD HL, DE           ; the row below
    LD (HL), 0x45
    INC HL
    LD (HL), 0x45
    RET

; in: B = y, C = x    out: HL = colour address of that square    changes A, DE
attr_addr:
    LD A, B
    RRA
    RRA
    RRA
    AND 0x1F             ; row = y / 8
    LD L, A
    LD H, 0
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL           ; row * 32
    LD A, C
    RRA
    RRA
    RRA
    AND 0x1F             ; column = x / 8
    LD E, A
    LD D, 0x58
    ADD HL, DE
    RET

; in: B = y, C = x (a multiple of 8)    changes A, B, DE, HL
draw_sprite:
    CALL scr_addr
    LD DE, ship
    LD B, 16
draw16:
    LD A, (DE)
    LD (HL), A
    INC DE
    INC L                ; the right half
    LD A, (DE)
    LD (HL), A
    INC DE
    DEC L
    CALL next_line
    DJNZ draw16
    RET

ship:            ; 16 rows of 2 bytes
    DEFB 0x01, 0x80, 0x01, 0x80, 0x03, 0xC0, 0x02, 0x40
    DEFB 0x06, 0x60, 0x07, 0xE0, 0x0F, 0xF0, 0x1B, 0xD8
    DEFB 0x3B, 0xDC, 0x7B, 0xDE, 0xFF, 0xFF, 0xFD, 0xBF
    DEFB 0xCF, 0xF3, 0x86, 0x61, 0x04, 0x20, 0x0A, 0x50

    INCLUDE "screen.asm"

    END 0x8000
