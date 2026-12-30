; The starfield of comet_02, as a file. Needs screen128.asm, plot.asm and random.asm
STARS     EQU 12
STARSIZE  EQU 5           ; y, x, speed, old y on each screen

; give every star a random place and a speed
scatter:
    LD IX, stars
    LD B, STARS
scatter_one:
    PUSH BC
    CALL random
    LD (IX+1), A
    CALL random
    CALL random
    CP 192
    JR C, keep
    SUB 64
keep:
    LD (IX+0), A
    LD (IX+3), A
    LD (IX+4), A
    POP BC
    LD A, B
    AND 1
    INC A
    LD (IX+2), A
    LD DE, STARSIZE
    ADD IX, DE
    DJNZ scatter_one
    RET

erase_stars:
    LD IX, stars
    LD B, STARS
erase_star:
    PUSH BC
    LD B, (IX+3)
    LD A, (screen_base)
    RLA
    JR NC, erase_byte
    LD B, (IX+4)
erase_byte:
    LD C, (IX+1)
    CALL scr_addr
    LD (HL), 0
    LD DE, STARSIZE
    ADD IX, DE
    POP BC
    DJNZ erase_star
    RET

move_stars:
    LD IX, stars
    LD B, STARS
    LD DE, STARSIZE
move_star:
    LD A, (IX+0)
    ADD A, (IX+2)
    CP 192
    JR C, moved
    SUB 192
moved:
    LD (IX+0), A
    ADD IX, DE
    DJNZ move_star
    RET

draw_stars:
    LD IX, stars
    LD B, STARS
draw_star:
    PUSH BC
    LD B, (IX+0)
    LD C, (IX+1)
    CALL plot
    LD A, (screen_base)
    RLA
    LD A, (IX+0)
    JR C, drew_hidden
    LD (IX+3), A
    JR drew_one
drew_hidden:
    LD (IX+4), A
drew_one:
    LD DE, STARSIZE
    ADD IX, DE
    POP BC
    DJNZ draw_star
    RET

stars: DEFS STARS * STARSIZE
