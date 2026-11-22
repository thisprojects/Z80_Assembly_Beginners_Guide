    ORG 0x8000

    CALL debug_init

    ; --- result = num1 + num2, as 32-bit numbers (100000 + 50000 = 150000) ---
    LD HL, (num1)        ; Low 16 bits of num1
    LD BC, (num2)        ; Low 16 bits of num2
    ADD HL, BC           ; Add the low words. Carry is SET if they overflowed
    LD (sum), HL         ; LD does not change the flags, so the carry survives
    LD HL, (num1 + 2)    ; High 16 bits of num1
    LD BC, (num2 + 2)    ; High 16 bits of num2
    ADC HL, BC           ; Add the high words PLUS the carry
    LD (sum + 2), HL

    ; --- result = num1 - num2 (100000 - 50000 = 50000) ---
    LD HL, (num1)
    LD BC, (num2)
    OR A                 ; Clear the carry: SBC subtracts it too
    SBC HL, BC           ; Subtract the low words. Carry is SET if we had to borrow
    LD (difference), HL
    LD HL, (num1 + 2)
    LD BC, (num2 + 2)
    SBC HL, BC           ; Subtract the high words AND the borrow
    LD (difference + 2), HL

    LD HL, msg_done
    CALL print_string
    LD A, 13
    RST 0x10

    RET

; Each 32-bit number is stored as two 16-bit words, low word first
num1:       DW 0x86A0, 0x0001    ; 0x000186A0 = 100000
num2:       DW 0xC350, 0x0000    ; 0x0000C350 = 50000
sum:        DS 4                 ; DS reserves 4 empty bytes
difference: DS 4

msg_done:   DB "32-bit add and subtract done", 0

    INCLUDE "debug_output.asm"
    END 0x8000
