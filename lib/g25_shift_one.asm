    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

    LD D, 0xFF           ; the picture
    LD E, 0              ; the spill, empty to begin with
    LD B, 3              ; shift 3 pixels
shift:
    SRL D                ; bit 0 of D falls into carry
    RR E                 ; and carry goes into the top of E
    DJNZ shift

    LD HL, 0x480F        ; middle of the screen: before
    LD B, 8
before:
    LD (HL), 0xFF
    INC H
    DJNZ before
    LD HL, 0x482F        ; one row lower: after
    LD B, 8
after:
    LD (HL), D
    INC L
    LD (HL), E
    DEC L
    INC H
    DJNZ after
    RET

    END 0x8000
