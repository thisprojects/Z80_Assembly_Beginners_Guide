; Print the message at HL, then stop for good
; Input: HL = address of a null-terminated message
; Needs print_string from debug_output.asm
fatal:
    CALL print_string
    DI                   ; Interrupts off, so HALT never wakes up
    HALT                 ; Stop here
