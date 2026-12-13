    ORG 0x8000

    CALL debug_init

    ; Add six values; the repeats should be ignored
    LD A, 4
    CALL add_unique
    LD A, 9
    CALL add_unique
    LD A, 4
    CALL add_unique
    LD A, 7
    CALL add_unique
    LD A, 9
    CALL add_unique
    LD A, 2
    CALL add_unique

    LD A, (list_len)
    CALL print_number    ; Shows 4
    LD A, ':'
    RST 0x10
    LD HL, list
    LD A, (list_len)
    LD B, A
show_list:
    LD A, ' '
    RST 0x10
    LD A, (HL)
    PUSH HL
    CALL print_number
    POP HL
    INC HL
    DJNZ show_list
    LD A, 13
    RST 0x10             ; Shows 4: 4 9 7 2

    RET

; Add A to the list unless it is already there.
; Output: carry set if the value is new but the list is full.
; Changes: A, BC, E, HL, flags
add_unique:
    LD E, A
    LD A, (list_len)
    OR A
    JR Z, add_at_end     ; empty list: nothing to search. This check matters,
                         ; because CPIR with BC = 0 would search 65536 bytes
    LD C, A
    LD B, 0              ; BC = how many entries to search
    LD HL, list
    LD A, E
    CPIR                 ; look for the value; Z is set if found
    RET Z                ; already in the list
add_at_end:
    LD A, (list_len)
    LD C, A              ; C = the length
    LD A, LIST_SIZE - 1
    CP C                 ; carry set if LIST_SIZE - 1 is below the length: full
    RET C
    LD B, 0
    LD HL, list
    ADD HL, BC           ; HL = the first free slot
    LD (HL), E
    LD HL, list_len
    INC (HL)             ; one more entry, counted in memory
    RET

LIST_SIZE EQU 16        ; the most entries the list can hold
list_len: DB 0
list:     DS LIST_SIZE

    INCLUDE "debug_output.asm"
    END 0x8000
