    ORG 0x8000

    CALL 0x0DAF
again:
    HALT                 ; start at the top of a frame
    LD A, 2
    OUT (0xFE), A        ; red while drawing
    CALL plot_sprite
    XOR A
    OUT (0xFE), A        ; black while waiting
    JR again

; draw the 8x8 ship with its top left corner at x, y
plot_sprite:
    LD A, 92             ; top line
    LD (y), A
    LD HL, ship
    LD B, 8              ; 8 lines
lines:
    LD A, 124            ; back to the left edge
    LD (x), A
    LD A, (HL)
    INC HL
    CALL plot_row
    LD A, (y)
    DEC A                ; y counts upwards, so this moves down
    LD (y), A
    DJNZ lines
    RET

; plot the 8 bits of A, starting at x, y. Keeps BC and HL.
plot_row:
    PUSH BC
    PUSH HL
    LD B, 8
bit_loop:
    RLCA
    PUSH AF
    PUSH BC
    CALL C, plot_here
    POP BC
    LD HL, x
    INC (HL)
    POP AF
    DJNZ bit_loop
    POP HL
    POP BC
    RET

plot_here:
    LD BC, (x)           ; C = x, B = y
    CALL 0x22E5
    RET

x:  DEFB 0
y:  DEFB 0

ship:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    END 0x8000
