    ORG 0x8000

    CALL debug_init

    LD HL, label_a
    CALL print_string
    LD A, 0
    CALL print_if_nonzero    ; Zero: prints nothing
    LD A, 13
    RST 0x10

    LD HL, label_b
    CALL print_string
    LD A, 9
    CALL print_if_nonzero    ; Prints 9
    LD A, 13
    RST 0x10

    LD HL, label_c
    CALL print_string
    LD A, 5
    OR A
    CALL NZ, print_number    ; The caller skips the call itself: prints 5
    LD A, 13
    RST 0x10

    RET

; Print A as a number, unless A is zero
print_if_nonzero:
    OR A                 ; Sets Z if A is 0
    RET Z                ; Zero: return without printing anything
    JP print_number      ; Otherwise print it. JP, not CALL: print_number's
                         ; own RET then returns straight to our caller

label_a: DB "a=", 0
label_b: DB "b=", 0
label_c: DB "c=", 0

    INCLUDE "debug_output.asm"
    END 0x8000
