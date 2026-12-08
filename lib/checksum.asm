    ORG 0x8000

    CALL debug_init

    LD HL, data
    LD B, data_len
    CALL checksum        ; A = checksum of the data as it is now
    LD HL, saved_sum
    CP (HL)              ; Does it match the one worked out earlier?
    JR NZ, changed
    LD HL, msg_ok
    JR report
changed:
    LD HL, msg_changed
report:
    CALL print_string
    LD A, 13
    RST 0x10

    RET

; XOR all the bytes together: a cheap way to spot a changed byte
; Input:  HL = first byte, B = count (at least 1)
; Output: A = the checksum. Changes: B, HL, flags
checksum:
    XOR A                ; start from 0
checksum_next:
    XOR (HL)
    INC HL
    DJNZ checksum_next
    RET

data:     DB 23, 4, 91, 17, 60
data_len  EQU $ - data
saved_sum:   DB 101      ; The checksum of those five numbers
msg_ok:      DB "data ok", 0
msg_changed: DB "data changed", 0

    INCLUDE "debug_output.asm"
    END 0x8000
