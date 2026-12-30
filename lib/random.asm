; Pseudo-random numbers, from Chapter 28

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
