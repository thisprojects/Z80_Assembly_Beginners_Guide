    ORG 0x8000

    CALL debug_init

    LD HL, 0x1234        ; show that HL comes back unchanged
    CALL say
    DB "Hello, ", 0      ; the text sits right after the CALL
    CALL say
    DB "inline!", 0
    LD A, 13
    RST 0x10

    LD A, L              ; still 52 (0x34)
    PUSH AF              ; print_number changes registers, so keep L on the stack
    LD A, H              ; still 18 (0x12)
    CALL print_number
    LD A, ' '
    RST 0x10
    POP AF
    CALL print_number
    LD A, 13
    RST 0x10             ; Shows Hello, inline! and then 18 52

    RET

; Print the zero-terminated text that follows the CALL, then carry on
; after the text. Preserves HL; changes A and flags.
say:
    EX (SP), HL          ; HL = the return address, which is where the text starts.
                         ; The caller's HL is now parked on the stack
say_char:
    LD A, (HL)
    INC HL
    OR A
    JR Z, say_done       ; HL is now just past the zero byte
    RST 0x10
    JR say_char
say_done:
    EX (SP), HL          ; put the caller's HL back, and leave the
    RET                  ; return address pointing after the text

    INCLUDE "debug_output.asm"
    END 0x8000
