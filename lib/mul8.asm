    ORG 0x8000

    CALL debug_init

    ; --- 23 * 19 = 437, which is 1 * 256 + 181 ---
    LD A, 23             ; the multiplier
    LD E, 19             ; the multiplicand
    CALL mul8
    CALL show_hl         ; Shows 1 181

    ; --- 200 * 200 = 40000, which is 156 * 256 + 64 ---
    LD A, 200
    LD E, 200
    CALL mul8
    CALL show_hl         ; Shows 156 64

    RET

; Multiply two unsigned bytes.
; Input:  A = multiplier, E = multiplicand
; Output: HL = A * E (16-bit)
; Changes: A, B, D, flags
mul8:
    LD HL, 0             ; the running product
    LD D, 0              ; DE = the multiplicand as a 16-bit number
    LD B, 8              ; one step for each bit of the multiplier
mul8_step:
    ADD HL, HL           ; product = product * 2
    RLCA                 ; the next multiplier bit, top one first, goes into carry
    JR NC, mul8_next     ; a 0 bit: skip the add (the doubling already happened)
    ADD HL, DE           ; a 1 bit adds the multiplicand
mul8_next:
    DJNZ mul8_step
    RET

; Print H and L as two separate numbers, then start a new line
show_hl:
    LD A, L
    PUSH AF              ; print_number changes registers, so keep L on the stack
    LD A, H
    CALL print_number
    LD A, ' '
    RST 0x10
    POP AF
    CALL print_number
    LD A, 13
    RST 0x10
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
