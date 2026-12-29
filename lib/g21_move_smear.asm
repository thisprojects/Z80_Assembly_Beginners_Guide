    ORG 0x8000

    CALL 0x0DAF          ; ROM: clear the screen
    LD A, 2
    CALL 0x1601          ; ROM: print to the upper screen
    LD HL, ship_udg
    LD (0x5C7B), HL      ; our UDG

    LD B, 10             ; row
    LD C, 0              ; column
step:
    CALL draw_udg
    INC C
    LD A, C
    CP 32
    JR NZ, step
    RET

; in: B = row, C = column    changes A
draw_udg:
    LD A, 22             ; AT
    RST 0x10
    LD A, B
    RST 0x10
    LD A, C
    RST 0x10
    LD A, 144
    RST 0x10
    RET

ship_udg:
    DEFB 0x18, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x66, 0x42

    END 0x8000
