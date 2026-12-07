    ORG 0x8000

DEBUG   EQU 1                ; set to 0 to leave out the debug messages

; A macro: the assembler pastes these two lines in wherever it is used
print_ch MACRO ch
    LD A, ch
    RST 0x10
    ENDM

    CALL debug_init

    print_ch 'O'
    print_ch 'K'
    print_ch 13

    IF DEBUG
    LD HL, msg_debug
    CALL print_string    ; assembled only when DEBUG is not 0
    ENDIF

    LD A, table_len      ; table_len is worked out by the assembler
    CALL print_number    ; Shows 5
    LD A, 13
    RST 0x10

    LD A, (words)        ; DW stores the low byte first
    CALL print_number    ; Shows 52, the low byte of 0x1234
    LD A, 13
    RST 0x10

    RET

    IF DEBUG
msg_debug:  DB "debug is on", 13, 0
    ENDIF
table:      DEFB 3, 1, 4, 1, 5      ; DEFB is another name for DB
table_end:
table_len   EQU table_end - table   ; a length, worked out at assembly time
words:      DEFW 0x1234             ; DEFW is another name for DW
buffer:     DEFS 8                  ; DEFS is another name for DS

    INCLUDE "debug_output.asm"
    END 0x8000
