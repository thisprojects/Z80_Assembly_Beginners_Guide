    ORG 0x8000

BORDER_PORT EQU 0xFE     ; a name for the port that sets the border

    LD A, 2              ; red
    OUT (BORDER_PORT), A
    RET                  ; back to BASIC

    END 0x8000
