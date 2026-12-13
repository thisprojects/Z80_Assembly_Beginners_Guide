; Player structure layout: 6 bytes total
    ORG 0x8000

PLAYER_X     EQU 0    ; Offset 0: x position (1 byte)
PLAYER_Y     EQU 1    ; Offset 1: y position (1 byte)
PLAYER_HP    EQU 2    ; Offset 2: health (1 byte)
PLAYER_SCORE EQU 3    ; Offset 3: score (2 bytes)
PLAYER_LIVES EQU 5    ; Offset 5: lives (1 byte)
PLAYER_SIZE  EQU 6    ; Total size of one player
PLAYER_COUNT EQU 4

    CALL debug_init

    ; One player: read, modify and write fields
    LD IX, player1       ; IX = address of player1
    LD (IX+PLAYER_HP), 10
    LD A, (IX+PLAYER_HP) ; hp = player1.health
    DEC A                ; player1.health = player1.health - 1
    LD (IX+PLAYER_HP), A
    LD (IX+PLAYER_X), 100 ; player1.x = 100

    ; Several players: set every player's health to 100
    LD IX, players       ; IX = the first player
    LD DE, PLAYER_SIZE
    LD B, PLAYER_COUNT
heal_loop:
    LD (IX+PLAYER_HP), 100
    ADD IX, DE           ; IX = the next player
    DJNZ heal_loop

    ; Show the results: player1's health (9) and x (100)
    LD A, (player1 + PLAYER_HP)
    CALL print_number
    LD A, ' '
    CALL print_char
    LD A, (player1 + PLAYER_X)
    CALL print_number
    LD A, 13
    RST 0x10
    ; Show the last player's health (100)
    LD A, (players + 3 * PLAYER_SIZE + PLAYER_HP)
    CALL print_number
    LD A, 13
    RST 0x10
    RET

player1: DS PLAYER_SIZE                 ; 6 bytes for one player
players: DS PLAYER_COUNT * PLAYER_SIZE  ; 24 bytes

    INCLUDE "debug_output.asm"
    END 0x8000
