    ORG 0x8000

    CALL debug_init

    ; Index 3 in an array of 5: valid
    LD A, 3
    LD B, 5
    CALL check_index
    OR A                 ; Is the result 0?
    JR NZ, report_error  ; No: handle the error
    LD HL, msg_ok
    CALL print_string    ; Should display: index ok
    JR first_done
report_error:
    LD HL, msg_bad
    CALL print_string
first_done:
    LD A, 13
    RST 0x10

    ; Index 7 in an array of 5: out of range
    LD A, 7
    LD B, 5
    CALL check_index
    OR A
    JR NZ, report_error2
    LD HL, msg_ok
    CALL print_string
    JR second_done
report_error2:
    LD HL, msg_bad
    CALL print_string    ; Should display: index out of range
second_done:
    LD A, 13
    RST 0x10

    RET

; Input: A = index, B = array length
; Output: A = 0 if the index is valid, 1 if it is out of range
; Changes: A, flags
check_index:
    CP B                 ; Compare index with length
    JR NC, bad_index     ; Index >= length: out of range
    XOR A                ; A = 0: success
    RET
bad_index:
    LD A, 1
    RET

msg_ok:  DB "index ok", 0
msg_bad: DB "index out of range", 0

    INCLUDE "debug_output.asm"
    END 0x8000
