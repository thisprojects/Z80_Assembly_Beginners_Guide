    ORG 0x8000

    CALL debug_init

    LD HL, msg_start
    CALL print_string

    LD BC, 13440         ; 349,440 T-states: five frames (a tenth of a second)
    CALL delay

    LD HL, msg_done
    CALL print_string    ; Shows: Waiting... done
    LD A, 13
    RST 0x10

    ; delay keeps the registers: check one of them
    LD A, 77
    LD BC, 3
    CALL delay
    CALL print_number    ; Shows 77
    LD A, 13
    RST 0x10

    RET

; Wait for about BC * 26 T-states, then return with every register unchanged.
; Input: BC = the count (not 0). Run it from RAM above 0x8000 so the timing is exact.
delay:
    PUSH AF
    PUSH BC
delay_loop:
    DEC BC               ;  6 T-states
    LD A, B              ;  4
    OR C                 ;  4  (DEC BC sets no flags, so test B and C together)
    JR NZ, delay_loop    ; 12 when it loops (7 on the last pass)
    POP BC
    POP AF
    RET

msg_start: DB "Waiting...", 0
msg_done:  DB " done", 0

    INCLUDE "debug_output.asm"
    END 0x8000
