; One pixel, from Chapter 28. Needs screen.asm or screen128.asm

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
