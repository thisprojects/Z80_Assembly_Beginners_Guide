    ORG 0x8000

    CALL debug_init

    ; --- Two ways to find a string's length ---
    LD HL, word_a
    CALL length_loop
    CALL print_number    ; Shows 5
    LD A, ' '
    RST 0x10
    LD HL, word_a
    CALL length_cpir
    CALL print_number    ; Shows 5
    LD A, 13
    RST 0x10

    ; --- Are two strings the same? ---
    LD HL, word_a
    LD DE, word_b
    CALL same_text
    LD HL, msg_same
    JR Z, say_it
    LD HL, msg_different
say_it:
    CALL print_string    ; Shows different
    LD A, 13
    RST 0x10

    LD HL, word_a
    LD DE, word_c
    CALL same_text
    LD HL, msg_same
    JR Z, say_it2
    LD HL, msg_different
say_it2:
    CALL print_string    ; Shows same
    LD A, 13
    RST 0x10

    ; --- Even parity: set bit 7 so the number of 1 bits is even ---
    LD A, 'C'            ; 0x43 has three 1 bits (odd)
    CALL add_even_parity
    CALL print_number    ; Shows 195, which is %11000011: four 1 bits
    LD A, ' '
    RST 0x10
    LD A, 'A'            ; 0x41 has two 1 bits (already even)
    CALL add_even_parity
    CALL print_number    ; Shows 65, unchanged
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

; Make the number of 1 bits in A even by setting bit 7 if needed.
; Input: A (bit 7 must be 0). Output: A. Changes: flags
add_even_parity:
    OR A                 ; set flags from A; P/V = 1 if the count of 1s is even
    RET PE               ; already even
    OR %10000000         ; make it even by adding a 1 bit
    RET

word_a:         DB "spark", 0
word_b:         DB "spare", 0
word_c:         DB "spark", 0
msg_same:       DB "same", 0
msg_different:  DB "different", 0

    INCLUDE "debug_output.asm"
    END 0x8000
