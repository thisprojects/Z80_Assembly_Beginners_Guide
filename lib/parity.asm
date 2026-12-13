    ORG 0x8000

    CALL debug_init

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

; Make the number of 1 bits in A even by setting bit 7 if needed.
; Input: A (bit 7 must be 0). Output: A. Changes: flags
add_even_parity:
    OR A                 ; set flags from A; P/V = 1 if the count of 1s is even
    RET PE               ; already even
    OR %10000000         ; make it even by adding a 1 bit
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
