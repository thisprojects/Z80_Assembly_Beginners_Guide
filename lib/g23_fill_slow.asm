    ORG 0x8000

    CALL 0x0DAF
    LD HL, 0x4000
    LD BC, 6144          ; every byte of pixels
fill:
    LD (HL), 0xFF
    INC HL
    DEC BC
    HALT                 ; one byte a frame, so we can watch
    LD A, B
    OR C
    JR NZ, fill
forever:
    JR forever

    END 0x8000
