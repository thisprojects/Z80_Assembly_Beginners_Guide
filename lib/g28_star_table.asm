STARS EQU 20
RECORD EQU 2              ; bytes for each star: y, x

    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    LD IX, stars         ; draw them all once
    LD B, STARS
first:
    PUSH BC
    CALL draw_star
    LD DE, RECORD
    ADD IX, DE
    POP BC
    DJNZ first

loop:
    HALT
    LD IX, stars
    LD B, STARS
each:
    PUSH BC
    CALL move_star
    LD DE, RECORD
    ADD IX, DE
    POP BC
    DJNZ each
    JR loop

; move the star at IX
move_star:
    CALL draw_star       ; XOR again: rubs it out
    INC (IX+0)           ; one line down
    LD A, (IX+0)
    CP 192
    JR C, draw_star
    LD (IX+0), 0         ; back to the top
draw_star:
    LD B, (IX+0)         ; y
    LD C, (IX+1)         ; x
    JP plot

; y, x for each star
stars:
    DEFB 3, 20
    DEFB 15, 200
    DEFB 24, 96
    DEFB 33, 150
    DEFB 47, 7
    DEFB 52, 240
    DEFB 64, 121
    DEFB 71, 61
    DEFB 83, 180
    DEFB 96, 33
    DEFB 101, 222
    DEFB 110, 88
    DEFB 122, 140
    DEFB 131, 12
    DEFB 139, 252
    DEFB 150, 75
    DEFB 158, 196
    DEFB 167, 108
    DEFB 176, 44
    DEFB 187, 163

    INCLUDE "plot.asm"
    INCLUDE "screen.asm"

    END 0x8000
