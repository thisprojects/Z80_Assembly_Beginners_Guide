    ORG 0x8000

    CALL debug_init

    ; Try each character in turn: print its value, or ? if not a digit
    LD HL, samples
next_sample:
    LD A, (HL)
    OR A
    JR Z, finished
    PUSH HL              ; print_number changes HL
    CALL ascii_digit
    JR C, not_digit
    CALL print_number
    JR printed
not_digit:
    LD A, '?'
    RST 0x10
printed:
    LD A, ' '
    RST 0x10
    POP HL
    INC HL
    JR next_sample
finished:
    LD A, 13
    RST 0x10             ; Shows 7 0 9 ? ? ?
    RET

; Turn a digit character into its value.
; Input:   A = a character
; Output:  carry clear and A = 0 to 9; or carry set if not a digit
; Changes: A, flags
ascii_digit:
    SUB '0'              ; '0'-'9' become 0-9
    RET C                ; below '0': carry is already set
    CP 10                ; carry set if A is 0-9...
    CCF                  ; ...so flip it: set now means "not a digit"
    RET

samples: DB "709/:x", 0

    INCLUDE "debug_output.asm"
    END 0x8000
