    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

loop:
    HALT
    CALL position
    CALL erase_sprite    ; rub it out
    CALL move_ship
    CALL think           ; the rest of a game would happen here
    CALL position
    CALL draw_sprite     ; draw it again
    JR loop

think:                   ; wastes about a third of a frame
    LD BC, 1000
waste:
    DEC BC
    LD A, B
    OR C
    JR NZ, waste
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

; in: B = y, C = x (a multiple of 8)    changes A, B, HL
erase_sprite:
    CALL scr_addr
    LD B, 16
erase16:
    LD (HL), 0
    INC L
    LD (HL), 0
    DEC L
    CALL next_line
    DJNZ erase16
    RET

; bounce ship_y between 0 and 176
move_ship:
    LD A, (ship_y)
    LD HL, dy
    ADD A, (HL)
    LD (ship_y), A
    OR A
    JR Z, turn
    CP 176
    RET NZ
turn:
    LD A, (HL)
    NEG
    LD (HL), A
    RET

; out: B = y, C = x    changes A
position:
    LD A, (ship_y)
    LD B, A
    LD C, 120
    RET

ship_y: DEFB 88
dy:     DEFB 1

ship:            ; 16 rows of 2 bytes
    DEFB 0x01, 0x80, 0x01, 0x80, 0x03, 0xC0, 0x02, 0x40
    DEFB 0x06, 0x60, 0x07, 0xE0, 0x0F, 0xF0, 0x1B, 0xD8
    DEFB 0x3B, 0xDC, 0x7B, 0xDE, 0xFF, 0xFF, 0xFD, 0xBF
    DEFB 0xCF, 0xF3, 0x86, 0x61, 0x04, 0x20, 0x0A, 0x50

    INCLUDE "screen.asm"

    END 0x8000
