; Main code
    ORG 0x8000

    CALL debug_init

    LD A, 5              ; Set up parameter in A
    CALL double_it       ; Call subroutine
    CALL print_number    ; Display result - should show 10
    LD A, 13
    RST 0x10            ; Newline
    RET                  ; The main program ends here

; Subroutine: doubles the value in A
double_it:
    ADD A, A             ; A = A * 2
    RET                  ; Return to caller

    INCLUDE "debug_output.asm"
    END 0x8000
