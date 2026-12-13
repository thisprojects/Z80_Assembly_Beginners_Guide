    ORG 0x8000

    CALL debug_init

    ; --- 100 / 7 = 14 remainder 2 ---
    LD D, 100
    LD C, 7
    CALL div8
    CALL show_result     ; Shows 14 2

    ; --- 255 / 10 = 25 remainder 5 ---
    LD D, 255
    LD C, 10
    CALL div8
    CALL show_result     ; Shows 25 5

    RET

; Divide one unsigned byte by another.
; Input:   D = number to divide, C = divisor (not 0)
; Output:  D = quotient, A = remainder
; Changes: A, B, D, flags
div8:
    XOR A                ; the remainder starts at 0
    LD B, 8              ; one step for each bit of the number
div8_step:
    SLA D                ; the top bit of D goes into carry...
    RLA                  ; ...and from there into the remainder
    CP C
    JR C, div8_next      ; remainder too small: this quotient bit is 0
    SUB C
    INC D                ; set the quotient bit (SLA D left it 0)
div8_next:
    DJNZ div8_step
    RET

; Print the quotient (D) and the remainder (A), then start a new line
show_result:
    PUSH AF              ; keep the remainder
    LD A, D
    CALL print_number    ; the quotient
    LD A, ' '
    RST 0x10
    POP AF
    CALL print_number    ; the remainder
    LD A, 13
    RST 0x10
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
