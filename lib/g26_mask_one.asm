    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    LD HL, 0x4000        ; fill the screen with a chequered pattern
background:
    LD A, H
    RRA                  ; carry = odd line?
    LD A, 0xAA
    JR NC, even
    LD A, 0x55
even:
    LD (HL), A
    INC HL
    LD A, H
    CP 0x58
    JR NZ, background

    LD HL, 0x488F        ; middle of the screen
    LD DE, ship
    LD B, 8
line:
    LD A, (DE)           ; mask
    LD C, A
    INC DE
    LD A, (HL)           ; the background
    AND C                ; cut a hole
    LD C, A
    LD A, (DE)           ; picture
    OR C                 ; fill it
    LD (HL), A
    INC DE
    INC H
    DJNZ line
    RET

ship:                    ; 8 pairs of mask, picture
    DEFB 0xC3, 0x18, 0x81, 0x18, 0x00, 0x3C, 0x00, 0x7E
    DEFB 0x00, 0xDB, 0x00, 0xFF, 0x00, 0x66, 0x00, 0x42

    END 0x8000
