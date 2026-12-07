    ORG 0x8000

    CALL debug_init

    ; Print the number of days in months 1, 2, 9 and 12
    LD A, 1
    CALL days_in_month
    CALL print_number
    LD A, ' '
    RST 0x10
    LD A, 2
    CALL days_in_month
    CALL print_number
    LD A, ' '
    RST 0x10
    LD A, 9
    CALL days_in_month
    CALL print_number
    LD A, ' '
    RST 0x10
    LD A, 12
    CALL days_in_month
    CALL print_number
    LD A, 13
    RST 0x10

    RET

; A = month number (1-12). Returns A = days in that month (not a leap year).
days_in_month:
    LD HL, month_days
    DEC A                ; month 1 is the first table entry, at offset 0
    LD E, A
    LD D, 0
    ADD HL, DE
    LD A, (HL)
    RET

month_days:
    DB 31, 28, 31, 30, 31, 30    ; January to June
    DB 31, 31, 30, 31, 30, 31    ; July to December

    INCLUDE "debug_output.asm"
    END 0x8000
