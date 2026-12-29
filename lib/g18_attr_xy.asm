    ORG 0x8000

    LD B, 10             ; row
    LD C, 12             ; column
    CALL attr_addr
    LD (HL), 0x30        ; yellow paper
    RET

; in: B = row 0-23, C = column 0-31    out: HL = attribute address
; changes DE
attr_addr:
    LD L, B
    LD H, 0
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL           ; row * 32
    LD DE, 0x5800
    ADD HL, DE
    LD E, C
    LD D, 0
    ADD HL, DE           ; + column
    RET

    END 0x8000
