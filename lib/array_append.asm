    ORG 0x8000

    CALL debug_init

    ; Add 60 to the end of my_array
    LD HL, my_array      ; HL points to the length byte
    LD A, (HL)           ; A = current length (3)
    INC A                ; A = new length (4)
    LD (HL), A           ; Update the length byte in memory
    LD D, 0
    LD E, A              ; DE = new length (4)
    ADD HL, DE           ; HL = my_array + 4 = address of the new last element
    LD (HL), 60          ; Write 60 there

    ; Show the new length and the value just added
    LD A, (my_array)
    CALL print_number    ; Shows 4
    LD A, ' '
    RST 0x10
    LD A, (my_array + 4)
    CALL print_number    ; Shows 60
    LD A, 13
    RST 0x10

    RET

my_array: DB 3, 10, 20, 30   ; Length byte (3), followed by 3 values
          DS 5               ; Reserve 5 extra bytes of room to grow

    INCLUDE "debug_output.asm"
    END 0x8000
