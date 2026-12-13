    ORG 0x8000

    CALL debug_init

    ; Put three nodes at the front of the list, one after another
    LD HL, node_a
    CALL push_front
    LD HL, node_b
    CALL push_front
    LD HL, node_c
    CALL push_front

    ; Walk the list from the head, printing each node's data
    LD HL, (list_head)
walk:
    LD A, H
    OR L                 ; a 16-bit zero test: 0 means the end of the list
    JR Z, walk_done
    PUSH HL              ; print_number changes HL
    INC HL
    INC HL               ; skip the two-byte link to reach the data
    LD A, (HL)
    CALL print_number
    LD A, ' '
    RST 0x10
    POP HL
    LD E, (HL)           ; DE = the link to the next node
    INC HL
    LD D, (HL)
    EX DE, HL            ; HL = the next node
    JR walk
walk_done:
    LD A, 13
    RST 0x10             ; Shows 9 8 7
    RET

; Add the node at HL to the front of the list.
; Changes: DE, HL, flags
push_front:
    LD DE, (list_head)   ; DE = the old first node
    LD (HL), E           ; the new node's link = the old first node
    INC HL
    LD (HL), D
    DEC HL               ; HL = the new node again
    LD (list_head), HL   ; the new node is now the front
    RET

list_head: DW 0          ; 0 = the list is empty

; Each node: two bytes of link, then one byte of data
node_a: DW 0             ; link (0 for now: push_front fills it in)
        DB 7             ; data
node_b: DW 0             ; link (0 for now: push_front fills it in)
        DB 8             ; data
node_c: DW 0             ; link (0 for now: push_front fills it in)
        DB 9             ; data

    INCLUDE "debug_output.asm"
    END 0x8000
