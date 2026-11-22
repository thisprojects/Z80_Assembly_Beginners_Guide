    ORG 0x8000

    CALL debug_init

    ; Print header
    LD HL, msg_header
    CALL print_string
    LD A, 13
    RST 0x10            ; Newline

    ; Count from 0 to 20, adding each number to a running total
    LD C, 0              ; C = counter
    LD B, 0              ; B = running total
main_loop:
    LD A, B
    ADD A, C
    LD B, A              ; Total = total + counter
    LD A, C
    CALL print_number    ; Display current value (it keeps B and C safe)
    LD A, ' '
    CALL print_char      ; Space separator

    INC C
    LD A, C
    CP 21                ; Reached 21 yet?
    JR NZ, main_loop     ; No - keep counting

    ; Finished counting
    LD A, 13
    RST 0x10            ; Newline
    LD A, 13
    RST 0x10            ; Newline

    ; Verify: 0 + 1 + ... + 20 = 210
    LD A, B
    CP 210
    JR NZ, verify_fail

    LD HL, msg_pass
    CALL print_string
    JR done

verify_fail:
    LD HL, msg_fail
    CALL print_string
    LD A, B
    CALL print_number

done:
    LD A, 13
    RST 0x10            ; Newline
    RET                  ; Return to BASIC

msg_header: DB "Counting 0 to 20:", 0
msg_pass:   DB "Verification PASSED", 0
msg_fail:   DB "FAILED! total = ", 0

    INCLUDE "debug_output.asm"

    END 0x8000
