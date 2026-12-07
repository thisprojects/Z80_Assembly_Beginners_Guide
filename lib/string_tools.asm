    ORG 0x8000

    CALL debug_init

    ; Show the original text
    LD HL, msg_text
    CALL print_string
    LD HL, original
    CALL print_string
    LD A, 13
    RST 0x10

    ; Work on a copy, so the original is never changed
    LD HL, original
    LD DE, buffer
    LD BC, original_len      ; Includes the terminator
    LDIR

    ; Run each command letter in turn
    LD HL, commands
next_command:
    LD A, (HL)
    OR A                     ; Zero byte: no more commands
    JR Z, finished
    PUSH HL                  ; Keep our place in the command list
    PUSH AF                  ; Keep the letter
    RST 0x10                 ; Print the letter...
    LD A, ':'
    RST 0x10                 ; ...a colon...
    LD A, 32
    RST 0x10                 ; ...and a space
    POP AF                   ; Get the letter back
    CALL run_command         ; Returns A = 0 for success, 1 for unknown
    OR A
    JR Z, command_ok
    LD HL, error_count
    INC (HL)                 ; Count the failure: add 1 to the byte at (HL)
command_ok:
    POP HL
    INC HL                   ; Next letter
    JR next_command

finished:
    LD HL, msg_errors
    CALL print_string
    LD A, (error_count)
    CALL print_number        ; Should display 1
    LD A, 13
    RST 0x10
    RET

; ---------------------------------------------------------------
; run_command: find the letter in A in the command list, then jump
; to the matching handler. A handler prints its result and returns
; A = 0. An unknown letter prints a message and returns A = 1.
; ---------------------------------------------------------------
run_command:
    LD HL, letters
    LD BC, letter_count
    CPIR                     ; Search for the letter in A
    JR NZ, unknown
    LD DE, letters + 1
    OR A
    SBC HL, DE               ; HL = position of the letter: 0, 1 or 2
    ADD HL, HL               ; x2, because each table entry is 2 bytes
    LD DE, handlers
    ADD HL, DE
    LD E, (HL)
    INC HL
    LD D, (HL)
    EX DE, HL
    JP (HL)                  ; The handler's RET returns to our caller
unknown:
    LD HL, msg_unknown
    CALL print_string
    LD A, 13
    RST 0x10
    LD A, 1                  ; Error code 1
    RET

; U: convert the buffer to upper case
cmd_upper:
    LD HL, buffer
upper_loop:
    LD A, (HL)
    OR A
    JR Z, upper_done         ; Terminator: finished
    CP 'a'
    JR C, upper_next         ; Below 'a': leave it alone
    CP 'z' + 1
    JR NC, upper_next        ; Above 'z': leave it alone
    RES 5, A                 ; Clearing bit 5 turns a-z into A-Z
    LD (HL), A
upper_next:
    INC HL
    JR upper_loop
upper_done:
    LD HL, buffer
    CALL print_string
    LD A, 13
    RST 0x10
    XOR A                    ; Success
    RET

; L: print the length of the buffer
cmd_length:
    LD HL, buffer
    XOR A                    ; Search for the terminator, 0
    LD B, A
    LD C, A                  ; BC = 0, so CPIR may examine up to 65536 bytes
    CPIR                     ; Stops after examining length + 1 bytes
    LD A, C                  ; BC is now 65535 - length, so C = 255 - length
    CPL                      ; A = length
    CALL print_number
    LD A, 13
    RST 0x10
    XOR A
    RET

; S: count the spaces in the buffer
cmd_spaces:
    LD HL, buffer
    LD D, 0                  ; D = number of spaces found
    LD BC, text_len          ; Do not search past the end of the text
    LD A, B
    OR C                     ; Empty text? CPIR with BC = 0 searches 65536 bytes
    JR Z, spaces_done
space_loop:
    LD A, ' '
    CPIR
    JR NZ, spaces_done       ; No more spaces
    INC D
    LD A, B
    OR C                     ; Was that match the last byte?
    JR NZ, space_loop
spaces_done:
    LD A, D
    CALL print_number
    LD A, 13
    RST 0x10
    XOR A
    RET

; --- Data ---
commands:    DB "ULSX", 0         ; The commands to run: X is not valid
letters:     DB "ULS"             ; Valid command letters...
letter_count EQU $ - letters
; The handlers, in the same order as the letters:
handlers:    DW cmd_upper, cmd_length, cmd_spaces

original:    DB "hello world", 0
original_len EQU $ - original
text_len     EQU original_len - 1
buffer:      DS original_len    ; Always big enough for the copy
error_count: DB 0

msg_text:    DB "text: ", 0
msg_unknown: DB "unknown command", 0
msg_errors:  DB "errors: ", 0

    INCLUDE "debug_output.asm"
    END 0x8000
