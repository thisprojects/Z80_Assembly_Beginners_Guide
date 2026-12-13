; Example: pass two parameters via registers
; add_numbers: adds B and C, returns result in A
    ORG 0x8000

    CALL debug_init

    LD B, 10
    LD C, 20
    CALL add_numbers
    CALL print_number    ; Display result - should show 30
    LD A, 13
    RST 0x10            ; Newline
    RET                  ; The main program ends here

add_numbers:
    LD A, B
    ADD A, C
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
