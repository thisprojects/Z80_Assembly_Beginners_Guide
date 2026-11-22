    ORG 0x8000

    CALL debug_init

    ; Caller: push two 16-bit parameters, call, then clean up
    LD HL, 10            ; first parameter
    PUSH HL
    LD HL, 20            ; second parameter
    PUSH HL
    CALL add_stack
    POP HL               ; discard the parameters: the caller cleans up
    POP HL               ; (POP does not touch A)
    CALL print_number    ; Display result - should show 30
    LD A, 13
    RST 0x10             ; Newline

    RET

; Subroutine: A = first + second (low bytes only)
; Stack parameters are only 16-bit, so the 8-bit values sit in the low bytes
add_stack:
    PUSH IX              ; Save the caller's IX (this pushes 2 more bytes)
    LD IX, 0
    ADD IX, SP           ; IX = SP, so (IX+0) is the saved IX
    LD A, (IX+6)         ; (IX+2) is the return address, (IX+4) the second parameter, (IX+6) the first
    ADD A, (IX+4)        ; A = first + second
    POP IX               ; Restore the caller's IX
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
