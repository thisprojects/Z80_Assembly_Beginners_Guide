    ORG 0x8000

    CALL debug_init

    LD A, 30
    ADD A, 20            ; A = 50
    CALL report

    LD A, -30
    ADD A, -20           ; A = -50
    CALL report

    LD A, 100
    ADD A, 100           ; Past 127, so A wraps round to -56
    CALL report

    LD A, -100
    ADD A, -100          ; Past -128, so A wraps round to 56
    CALL report

    RET

; Print what the flags say about the last addition.
; CALL leaves the flags alone, so they are still set here.
report:
    JP PE, is_overflow   ; Check P/V first
    JP M, is_negative    ; No overflow, so S gives the sign
    LD HL, msg_positive
    JR show
is_negative:
    LD HL, msg_negative
    JR show
is_overflow:
    LD HL, msg_overflow
show:
    CALL print_string
    LD A, 13
    RST 0x10
    RET

msg_positive: DB "positive", 0
msg_negative: DB "negative", 0
msg_overflow: DB "overflow", 0

    INCLUDE "debug_output.asm"
    END 0x8000
