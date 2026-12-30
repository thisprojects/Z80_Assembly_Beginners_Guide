    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    CALL draw_star
loop:
    HALT
    CALL draw_star       ; XOR again: rubs it out
    LD HL, star_y
    INC (HL)             ; one line down
    LD A, (HL)
    CP 192
    JR C, on_screen
    LD (HL), 0           ; off the bottom: back to the top
on_screen:
    CALL draw_star
    JR loop

draw_star:
    LD A, (star_y)
    LD B, A
    LD C, 128            ; x
    JP plot              ; its RET returns for us

star_y: DEFB 0

; flip the pixel at B = y, C = x    changes A, B, HL
plot:
    CALL scr_addr
    LD A, C
    AND 7                ; how far into the byte
    LD B, A
    LD A, 0x80           ; the leftmost pixel
    JR Z, plot_it
plot_shift:
    RRCA                 ; one pixel right
    DJNZ plot_shift
plot_it:
    XOR (HL)             ; a second time puts it back
    LD (HL), A
    RET

    INCLUDE "screen.asm"

    END 0x8000
