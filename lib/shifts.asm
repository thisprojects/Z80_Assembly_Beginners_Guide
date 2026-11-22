    ORG 0x8000

    CALL debug_init

    ; --- 7 x 10, worked as (7 x 4 + 7) x 2 ---
    LD HL, label_x10
    CALL print_string
    LD A, 7
    LD C, A              ; C = 7 (keep the original)
    SLA A                ; A = 14   (x2)
    SLA A                ; A = 28   (x4)
    ADD A, C             ; A = 35   (x5)
    SLA A                ; A = 70   (x10)
    CALL print_number    ; Should display 70
    LD A, 13
    RST 0x10

    ; --- Double the 16-bit value 300 ---
    LD HL, label_double
    CALL print_string
    LD HL, 300           ; H = 1, L = 44
    SLA L                ; L = 88, carry = 0
    RL H                 ; H = 2: HL is now 600 (2 * 256 + 88)
    PUSH HL              ; print_number uses HL internally
    LD A, H
    CALL print_number    ; Should display 2
    LD A, 32
    RST 0x10
    POP HL
    LD A, L
    CALL print_number    ; Should display 88
    LD A, 13
    RST 0x10

    ; --- Divide 13 by 2: the bit that falls off the end goes into the carry flag ---
    LD HL, label_half
    CALL print_string
    LD A, 13             ; %00001101
    SRL A                ; A = %00000110 (6). The bit that fell off was 1,
                         ; so the carry flag is now SET: 13 was odd
    CALL print_number    ; Should display 6
    LD A, 13
    RST 0x10

    ; --- Signed divide by 2: %11111100 (-4) becomes %11111110 (-2) ---
    LD HL, label_sra
    CALL print_string
    LD A, %11111100      ; -4
    SRA A                ; A = %11111110: -2, which is -4 divided by 2
    CALL print_number    ; Should display 254 (%11111110, which is -2)
    LD A, 13
    RST 0x10

    RET

label_x10:    DB "x10:    ", 0
label_double: DB "double: ", 0
label_half:   DB "half:   ", 0
label_sra:    DB "sra:    ", 0

    INCLUDE "debug_output.asm"
    END 0x8000
