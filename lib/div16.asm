    ORG 0x8000

    CALL debug_init

    ; --- 1000 / 7 = 142 remainder 6 ---
    LD HL, 1000
    LD C, 7
    CALL div16
    CALL show_result     ; Shows 0 142 6

    ; --- 65535 / 255 = 257 remainder 0, which is 1 * 256 + 1 ---
    LD HL, 65535
    LD C, 255
    CALL div16
    CALL show_result     ; Shows 1 1 0

    ; --- Dividing by zero is reported, not attempted ---
    LD HL, 1000
    LD C, 0
    CALL div16
    JR NC, finished
    LD HL, msg_zero
    CALL print_string    ; Shows divide by zero
    LD A, 13
    RST 0x10
finished:
    RET

; Divide a 16-bit number by a byte (both unsigned).
; Input:   HL = number to divide, C = divisor
; Output:  HL = quotient, A = remainder, carry clear;
;          or carry set if C is 0
; Changes: A, B, HL, flags
div16:
    LD A, C
    OR A
    JR Z, div16_zero
    XOR A                ; the remainder starts at 0
    LD B, 16             ; one step for each bit of the number
div16_step:
    ADD HL, HL           ; the top bit of HL goes into carry...
    RLA                  ; ...and from there into the remainder
    JR C, div16_take     ; the remainder passed 255: the divisor fits
    CP C
    JR C, div16_next     ; remainder too small: this quotient bit is 0
div16_take:
    SUB C
    INC L                ; set the quotient bit (ADD HL, HL left it 0)
div16_next:
    DJNZ div16_step
    OR A                 ; clear carry: success
    RET
div16_zero:
    SCF                  ; Set Carry Flag: report the error
    RET

; Print H, L and A as three numbers, then start a new line
show_result:
    PUSH AF              ; the remainder
    LD A, L
    PUSH AF
    LD A, H
    CALL print_number
    LD A, ' '
    RST 0x10
    POP AF
    CALL print_number
    LD A, ' '
    RST 0x10
    POP AF
    CALL print_number
    LD A, 13
    RST 0x10
    RET

msg_zero: DB "divide by zero", 0

    INCLUDE "debug_output.asm"
    END 0x8000
