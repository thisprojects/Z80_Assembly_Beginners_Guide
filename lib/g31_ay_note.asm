    ORG 0x8000

    LD BC, 0xFFFD        ; choose a register
    LD A, 0
    OUT (C), A
    LD B, 0xBF           ; 0xBFFD: its value
    LD A, 252
    OUT (C), A           ; channel A pitch, low byte: about 440 Hz
    LD BC, 0xFFFD        ; choose a register
    LD A, 1
    OUT (C), A
    LD B, 0xBF           ; 0xBFFD: its value
    LD A, 0
    OUT (C), A           ; pitch, high byte
    LD BC, 0xFFFD        ; choose a register
    LD A, 7
    OUT (C), A
    LD B, 0xBF           ; 0xBFFD: its value
    LD A, %00111110
    OUT (C), A           ; mixer: a 0 bit is on. Tone on A only
    LD BC, 0xFFFD        ; choose a register
    LD A, 8
    OUT (C), A
    LD B, 0xBF           ; 0xBFFD: its value
    LD A, 15
    OUT (C), A           ; channel A volume, 0 to 15
    RET

    END 0x8000
