    ORG 0x8000

    CALL debug_init

    LD HL, word_a
    LD DE, word_b
    CALL same_text
    CALL report          ; Shows different

    LD HL, word_a
    LD DE, word_c
    CALL same_text
    CALL report          ; Shows same

    RET

; Print "same" or "different" from the Z flag, then start a new line.
report:
    LD HL, msg_same
    JR Z, report_print
    LD HL, msg_different
report_print:
    CALL print_string
    LD A, 13
    RST 0x10
    RET

; Compare two zero-terminated strings.
; Input: HL, DE = the strings. Output: Z set if they are identical.
; Changes: A, DE, HL, flags
same_text:
    LD A, (DE)
    CP (HL)
    RET NZ               ; a different character: NZ is the answer
    OR A
    RET Z                ; both ended together: Z is the answer
    INC DE
    INC HL
    JR same_text

word_a:         DB "spark", 0
word_b:         DB "spare", 0
word_c:         DB "spark", 0
msg_same:       DB "same", 0
msg_different:  DB "different", 0

    INCLUDE "debug_output.asm"
    END 0x8000
