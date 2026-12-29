    ORG 0x8000

BORDER_PORT EQU 0xFE

    XOR A                ; start at 0, black
next:
    OUT (BORDER_PORT), A
    INC A
    AND 7                ; after 7 comes 0 again
    JR next

    END 0x8000
