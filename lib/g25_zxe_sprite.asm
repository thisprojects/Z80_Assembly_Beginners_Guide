    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

loop:
    HALT
    CALL position
    CALL erase_sprite
    CALL move_ship
    CALL position
    CALL draw_sprite
    JR loop

; draw the ship at any x, using the copy that is already shifted
; in: B = y, C = x (0-232)    changes A, B, DE, HL
draw_sprite:
    LD A, C
    AND 7
    ADD A, A             ; a table of words
    LD E, A
    LD D, 0
    LD HL, ship_frame0_shifts
    ADD HL, DE
    LD E, (HL)
    INC HL
    LD D, (HL)           ; DE = the right copy
    JP draw_copy

; copy 16 rows of 3 bytes to the screen.  in: DE = data, B = y, C = x    changes A, B, DE, HL
draw_copy:
    CALL scr_addr
    LD B, 16
copy3:
    LD A, (DE)
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)
    LD (HL), A
    INC DE
    DEC L
    DEC L
    CALL next_line
    DJNZ copy3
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

; bounce ship_x between 0 and 232
move_ship:
    LD A, (ship_x)
    LD HL, dx
    ADD A, (HL)
    LD (ship_x), A
    OR A
    JR Z, turn
    CP 232
    RET NZ
turn:
    LD A, (HL)
    NEG
    LD (HL), A
    RET

; out: B = y, C = x    changes A
position:
    LD A, (ship_x)
    LD C, A
    LD B, 96
    RET

ship_x: DEFB 20
dx:     DEFB 1

    INCLUDE "screen.asm"
    INCLUDE "ship_sprite.asm"

    END 0x8000
