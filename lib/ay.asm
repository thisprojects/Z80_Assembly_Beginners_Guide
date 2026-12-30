; The AY sound chip of the 128K, from Chapter 31
AY_SEL EQU 0xFFFD        ; choose a register here

; in: A = register, E = value. A and E are kept, BC is not
ay_write:
    LD BC, AY_SEL
    OUT (C), A           ; which register
    LD B, 0xBF           ; 0xBFFD: write to it
    OUT (C), E
    RET
