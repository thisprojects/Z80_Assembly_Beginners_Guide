; Debugging example: verify a loop counter
; (print_number and print_char both leave B alone)
    ORG 0x8000

    CALL debug_init

    LD B, 5
debug_loop:
    LD A, B
    CALL print_number    ; Print current counter value
    LD A, ' '
    CALL print_char      ; Print space separator
    DJNZ debug_loop
    LD A, 13
    RST 0x10            ; Newline
    ; Should display: 5 4 3 2 1
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
