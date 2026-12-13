    ORG 0x8000

INK_COLOUR EQU 7                ; white
PAPER      EQU 2                ; red
BRIGHT     EQU 64
COLOUR     EQU PAPER * 8 + INK_COLOUR + BRIGHT

CELL_ROW   EQU 10
COLUMN     EQU 12
CELL_ADDR  EQU 0x5800 + CELL_ROW * 32 + COLUMN

    LD A, COLOUR
    LD (CELL_ADDR), A        ; colour one character cell
    RET

    END 0x8000
