    ORG 0x8000

    CALL 0x0DAF
    LD A, %10110101      ; the eight pixels
    LD B, 8
bit_loop:
    RLCA                 ; next bit into the carry flag
    PUSH AF
    PUSH BC
    CALL C, plot_here    ; a 1 bit means a dot
    POP BC
    LD HL, x
    INC (HL)             ; one pixel to the right
    POP AF
    DJNZ bit_loop
    RET

plot_here:
    LD BC, (x)           ; C = x, B = y
    CALL 0x22E5
    RET

x:  DEFB 124
y:  DEFB 88

    END 0x8000
