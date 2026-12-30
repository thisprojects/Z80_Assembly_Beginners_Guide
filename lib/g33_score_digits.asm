    ORG 0x8000

    CALL 0x0DAF
    LD A, 2
    CALL 0x1601
    LD B, 25             ; 25 aliens shot
each_alien:
    PUSH BC
    LD HL, score + 4     ; the tens digit
    LD B, 7              ; worth 70 points
    CALL add_digit
    POP BC
    DJNZ each_alien
    LD HL, score
    LD B, 6
print:
    LD A, (HL)
    RST 0x10
    INC HL
    DJNZ print
    RET

; add B (0 to 9) to the digit at HL, carrying to the left
add_digit:
    LD A, (HL)
    ADD A, B
    CP '9' + 1
    JR C, store
    SUB 10
    LD (HL), A
    DEC HL
    LD B, 1              ; carry one
    JR add_digit
store:
    LD (HL), A
    RET

score: DEFM "000000"     ; characters, ready to print

    END 0x8000
