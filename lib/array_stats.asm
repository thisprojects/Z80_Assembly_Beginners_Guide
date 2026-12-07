    ORG 0x8000

    CALL debug_init

    LD HL, data
    LD B, data_len
    CALL find_max
    CALL print_number    ; Shows 91
    LD A, ' '
    RST 0x10

    LD HL, data
    LD B, data_len
    CALL find_min
    CALL print_number    ; Shows 4
    LD A, ' '
    RST 0x10

    LD HL, data
    LD B, data_len
    CALL checksum
    CALL print_number    ; Shows 101
    LD A, 13
    RST 0x10

    RET

; Largest byte in a list.
; Input:  HL = first byte, B = count (at least 1)
; Output: A = the largest. Changes: B, HL, flags
find_max:
    LD A, (HL)           ; start with the first element as the best so far
    INC HL
    DEC B                ; one element is already dealt with
    RET Z                ; (a one-element list is finished)
find_max_next:
    CP (HL)
    JR NC, find_max_keep ; best so far >= this one: keep it
    LD A, (HL)           ; otherwise this one is the new best
find_max_keep:
    INC HL
    DJNZ find_max_next
    RET

; Smallest byte in a list. Same inputs and outputs as find_max.
find_min:
    LD A, (HL)
    INC HL
    DEC B
    RET Z
find_min_next:
    CP (HL)
    JR C, find_min_keep  ; best so far < this one: keep it
    LD A, (HL)
find_min_keep:
    INC HL
    DJNZ find_min_next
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

    INCLUDE "debug_output.asm"
    END 0x8000
