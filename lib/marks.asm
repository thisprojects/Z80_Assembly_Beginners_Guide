    ORG 0x8000

MARK_COUNT EQU 6             ; must be at least 1
PASS_MARK  EQU 60

    CALL debug_init

    LD HL, msg_total
    CALL print_string
    CALL add_marks           ; HL = the total
    LD (total), HL
    CALL print_word          ; Shows 416
    CALL new_line

    LD HL, msg_average
    CALL print_string
    LD HL, (total)
    LD C, MARK_COUNT
    CALL div16               ; HL = average, A = remainder
    PUSH AF
    LD A, L                  ; an average of marks fits in one byte
    CALL print_number        ; Shows 69
    LD HL, msg_remainder
    CALL print_string
    POP AF
    CALL print_number        ; Shows 2
    CALL new_line

    LD HL, msg_highest
    CALL print_string
    CALL highest_mark
    CALL print_number        ; Shows 91
    CALL new_line

    LD HL, msg_passed
    CALL print_string
    CALL count_passes
    CALL print_number        ; Shows 4
    CALL new_line

    ; Check the total against the one added up by hand
    LD HL, (total)
    LD DE, 416
    OR A                     ; clear carry before SBC
    SBC HL, DE               ; Z set if they are equal
    LD HL, msg_ok            ; LD leaves the flags alone
    JR Z, report
    LD HL, msg_wrong
report:
    CALL print_string
    CALL new_line
    RET

; Add up the marks.
; Output: HL = total. Changes: B, DE, IX, flags
add_marks:
    LD IX, marks
    LD HL, 0                 ; the running total, 16 bits wide
    LD D, 0
    LD B, MARK_COUNT
add_next:
    LD E, (IX+0)             ; DE = this mark
    ADD HL, DE
    INC IX
    DJNZ add_next
    RET

; Output: A = the highest mark. Changes: B, HL, flags
highest_mark:
    LD HL, marks
    LD B, MARK_COUNT
    LD A, 0                  ; no mark can be lower than this
highest_next:
    CP (HL)
    JR NC, highest_keep      ; best so far >= this one
    LD A, (HL)
highest_keep:
    INC HL
    DJNZ highest_next
    RET

; Output: A = how many marks reach PASS_MARK. Changes: B, C, HL, flags
count_passes:
    LD HL, marks
    LD B, MARK_COUNT
    LD C, 0
pass_next:
    LD A, (HL)
    CP PASS_MARK
    JR C, pass_skip          ; carry set: below the pass mark
    INC C
pass_skip:
    INC HL
    DJNZ pass_next
    LD A, C
    RET

; Divide a 16-bit number by a byte (Chapter 9's div8 widened to 16 bits,
; without a zero check: MARK_COUNT is never 0).
; Input: HL, C = divisor. Output: HL = quotient, A = remainder
; Changes: A, B, HL, flags
div16:
    XOR A
    LD B, 16
div16_step:
    ADD HL, HL
    RLA
    JR C, div16_take
    CP C
    JR C, div16_next
div16_take:
    SUB C
    INC L
div16_next:
    DJNZ div16_step
    RET

; Print HL as a number from 0 to 65535.
; Changes: A, BC, DE, HL, flags
print_word:
    LD B, H
    LD C, L
    CALL 0x2D2B              ; ROM: the same two calls as print_number
    CALL 0x2DE3
    RET

; Start a new line. Changes: A, flags
new_line:
    LD A, 13
    RST 0x10
    RET

; --- Data ---
marks:         DB 67, 82, 45, 91, 58, 73
total:         DW 0
msg_total:     DB "total: ", 0
msg_average:   DB "average: ", 0
msg_remainder: DB " remainder ", 0
msg_highest:   DB "highest: ", 0
msg_passed:    DB "passed: ", 0
msg_ok:        DB "total check PASSED", 0
msg_wrong:     DB "total check FAILED", 0

    INCLUDE "debug_output.asm"
    END 0x8000
