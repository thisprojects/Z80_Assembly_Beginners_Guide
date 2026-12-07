    ORG 0x8000

    CALL debug_init

    LD HL, label_1
    CALL print_string
    LD A, 100
    LD B, 4
    CALL show_average        ; 100 / 4 = 25

    LD HL, label_2
    CALL print_string
    LD A, 50
    LD B, 0
    CALL show_average        ; Count is 0: divide fails, and so does average

    LD HL, label_3
    CALL print_string
    LD A, 255
    LD B, 2
    CALL show_average        ; 127 is not below 100: average fails

    LD HL, label_4
    CALL print_string
    LD A, 9
    LD B, 3
    CALL show_average        ; 9 / 3 = 3

    RET

; Print the average of A (the total) over B (the count), or "error"
show_average:
    CALL average
    JR C, show_error         ; Carry set: report the error
    CALL print_number
    JR show_done
show_error:
    LD HL, msg_error
    CALL print_string
show_done:
    LD A, 13
    RST 0x10
    RET

; Input: A = total, B = count
; Output: A = average, carry clear; or carry SET if the count is 0
;         or the average is 100 or more
; Changes: A, C, D, flags
average:
    CALL divide              ; A = total / count, or carry set if count is 0
    RET C                    ; divide failed: its carry flag is already set,
                             ; so just pass the error up to our caller
    CP 100                   ; Carry is set if A < 100
    JR C, average_ok
    SCF                      ; 100 or more: report an error too
    RET
average_ok:
    OR A                     ; Clear the carry flag: success
    RET

label_1:   DB "100 / 4: ", 0
label_2:   DB "50 / 0:  ", 0
label_3:   DB "255 / 2: ", 0
label_4:   DB "9 / 3:   ", 0
msg_error: DB "error", 0

    INCLUDE "divide.asm"
    INCLUDE "debug_output.asm"
    END 0x8000
