    ORG 0x8000

    CALL debug_init

    ; --- 16-bit load, increment, store and compare ---
    LD HL, (counter)     ; HL = the 16-bit word stored at counter
    INC HL
    LD (counter), HL     ; Store it back: counter is now 1001

    LD DE, 1001
    OR A                 ; Clear the carry flag (SBC subtracts it too)
    SBC HL, DE           ; HL = HL - DE. Z set if they were equal,
    JR NZ, different     ; carry set if HL was smaller than DE
    LD HL, msg_equal
    CALL print_string    ; Should display: counter ok
    JR compare_done
different:
    LD HL, msg_different
    CALL print_string
compare_done:
    LD A, 13
    RST 0x10

    ; --- 500 compared with 300 ---
    LD HL, 500
    LD DE, 300
    OR A
    SBC HL, DE
    JR C, smaller
    LD HL, msg_ge
    JR cmp_print
smaller:
    LD HL, msg_lt
cmp_print:
    CALL print_string    ; Should display: 500 >= 300
    LD A, 13
    RST 0x10

    ; --- EX DE, HL swaps the two pairs ---
    LD HL, 1
    LD DE, 2
    EX DE, HL            ; HL = 2, DE = 1
    PUSH DE
    LD A, L
    CALL print_number    ; Should display 2
    LD A, 32
    RST 0x10
    POP DE
    LD A, E
    CALL print_number    ; Should display 1
    LD A, 13
    RST 0x10

    ; --- The shadow registers keep their own BC ---
    LD BC, 5
    EXX                  ; Switch to BC', DE', HL'
    LD BC, 9             ; This BC' is separate from the first
    EXX                  ; Switch back: BC is 5 again
    LD A, C
    CALL print_number    ; Should display 5
    LD A, 13
    RST 0x10

    ; --- DEC BC does not set the Zero flag, so test B and C by hand ---
    LD BC, 1
    DEC BC
    LD A, B
    OR C                 ; Zero only if both bytes are zero
    JR NZ, not_zero
    LD HL, msg_bc_zero
    CALL print_string    ; Should display: bc zero
not_zero:
    LD A, 13
    RST 0x10

    RET                  ; EXX has run an even number of times

counter:        DW 1000
msg_equal:      DB "counter ok", 0
msg_different:  DB "counter wrong", 0
msg_ge:         DB "500 >= 300", 0
msg_lt:         DB "500 < 300", 0
msg_bc_zero:    DB "bc zero", 0

    INCLUDE "debug_output.asm"
    END 0x8000
