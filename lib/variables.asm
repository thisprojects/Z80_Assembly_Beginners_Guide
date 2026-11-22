    ORG 0x8000

    CALL debug_init          ; Open the screen channel (do this first)

    LD HL, my_string         ; HL = the address of the first character
    CALL print_string        ; Print characters until the zero byte. Prints: Hello
    LD A, 13
    RST 0x10                 ; Newline

    RET                      ; Return to BASIC

; --- Data ---
my_string: DB "Hello", 0

    INCLUDE "debug_output.asm"
    END 0x8000