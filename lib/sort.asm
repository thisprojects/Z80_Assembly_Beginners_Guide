    ORG 0x8000

    CALL debug_init

    LD HL, numbers
    LD B, 6
    CALL print_list      ; Shows 9 3 7 3 8 1

    LD HL, numbers
    LD B, 6
    CALL sort

    LD HL, numbers
    LD B, 6
    CALL print_list      ; Shows 1 3 3 7 8 9

    RET

; Sort bytes into ascending order (bubble sort).
; Input:  HL = first element, B = number of elements
; Changes: A, B, C, D, E, flags
sort:
    LD A, B
    CP 2
    RET C                ; none or one element: already sorted
    DEC A
    LD C, A              ; C = number of neighbouring pairs
sort_pass:
    PUSH HL              ; remember where the array starts
    LD B, C              ; B = pairs left to compare in this pass
    LD D, 0              ; D = 1 once this pass has swapped anything
sort_pair:
    LD A, (HL)           ; the left element
    INC HL
    CP (HL)              ; compare with the right one
    JR C, sort_ordered   ; left < right: leave them
    JR Z, sort_ordered   ; equal: leave them too, or this could swap forever
    LD E, (HL)           ; left > right: swap
    LD (HL), A
    DEC HL
    LD (HL), E
    INC HL
    LD D, 1
sort_ordered:
    DJNZ sort_pair
    POP HL               ; back to the start of the array
    LD A, D
    OR A
    JR NZ, sort_pass     ; something moved, so go round again
    RET

; Print B bytes starting at HL as numbers separated by spaces
print_list:
    LD A, (HL)
    PUSH HL
    CALL print_number
    LD A, ' '
    RST 0x10
    POP HL
    INC HL
    DJNZ print_list
    LD A, 13
    RST 0x10
    RET

numbers: DB 9, 3, 7, 3, 8, 1

    INCLUDE "debug_output.asm"
    END 0x8000
