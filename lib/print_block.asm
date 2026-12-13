    ORG 0x8000

    CALL debug_init

    LD DE, message                  ; DE = address of the text
    LD BC, message_end - message    ; BC = how many characters to print
    CALL 0x203C                     ; ROM routine: print BC bytes from DE
    LD A, 13
    RST 0x10                        ; Newline

    RET

message:     DB "Printed with one CALL!"
message_end:

    INCLUDE "debug_output.asm"
    END 0x8000
