    ORG 0x8000

    CALL debug_init

    LD HL, word
    CALL length_loop
    CALL print_number    ; Shows 5
    LD A, ' '
    RST 0x10
    LD HL, word
    CALL length_cpir
    CALL print_number    ; Shows 5
    LD A, 13
    RST 0x10

    RET

; Length of a zero-terminated string, counting with a loop.
; Input: HL = string. Output: A = length. Changes: B, HL, flags
length_loop:
    LD B, 0
length_next:
    LD A, (HL)
    OR A
    JR Z, length_done
    INC B
    INC HL
    JR length_next
length_done:
    LD A, B
    RET

; The same job with CPIR (strings up to 255 characters).
; Input: HL = string. Output: A = length. Changes: BC, HL, flags
length_cpir:
    XOR A                ; search for the zero byte
    LD B, A
    LD C, A              ; BC = 0 means "up to 65536 bytes"
    CPIR                 ; stops one past the zero, having counted every byte in BC
    LD A, C
    CPL                  ; BC went down by (length + 1); -C - 1 = length
    RET

word: DB "spark", 0

    INCLUDE "debug_output.asm"
    END 0x8000
