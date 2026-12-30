STARS EQU 20
RECORD EQU 3              ; bytes for each star: y, x, speed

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
    LD A, (IX+0)
    ADD A, (IX+2)        ; speed 1 or 2
    CP 192
    JR C, on_screen
    SUB 192              ; back to the top
on_screen:
    LD (IX+0), A
draw_star:
    LD B, (IX+0)         ; y
    LD C, (IX+1)         ; x
    JP plot

; give every star a random place and a speed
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
    LD A, B
    AND 1
    INC A                ; every other star is twice as fast
    LD (IX+2), A
    LD DE, RECORD
    ADD IX, DE
    DJNZ scatter_one
    RET

stars: DEFS STARS * RECORD

    INCLUDE "random.asm"
    INCLUDE "plot.asm"
    INCLUDE "screen.asm"

    END 0x8000
