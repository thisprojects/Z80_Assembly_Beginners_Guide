STARS EQU 20
RECORD EQU 2              ; bytes for each star: y, x

    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    CALL scatter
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

; give every star a random place
scatter:
    LD IX, stars
    LD B, STARS
scatter_one:
    PUSH BC
    CALL random
    LD (IX+1), A         ; x
    CALL random          ; throw one away: neighbours are too alike
    CALL random
    CP 192
    JR C, keep
    SUB 64               ; y has to be on the screen
keep:
    LD (IX+0), A         ; y
    POP BC
    LD DE, RECORD
    ADD IX, DE
    DJNZ scatter_one
    RET

; out: A = a number from 0 to 255    changes DE, HL
random:
    LD HL, (seed)
    LD D, H
    LD E, L
    ADD HL, HL
    ADD HL, HL
    ADD HL, DE           ; seed * 5
    INC HL               ; + 1
    LD (seed), HL
    LD A, H              ; the high byte is the more random one
    RET

seed: DEFW 0x5A3C

stars: DEFS STARS * RECORD

    INCLUDE "plot.asm"
    INCLUDE "screen.asm"

    END 0x8000
