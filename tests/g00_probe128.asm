; Tooling check for the 128K section, not a book listing. It proves that a program loaded from a
; pasmo --tapbas tape on a 128K can call the ROM, page RAM, drive the AY chip and show the
; second screen. Expected: five lines of text and a red bar below them, until a key is pressed.
BANKM       equ $5B5C
AY_SEL      equ $FFFD

        ORG 0x8000
start:
        call 3503               ; ROM: clear screen
        ld a,2
        call 5633               ; ROM: open upper screen
        ld a,4
        call 8859               ; ROM: border
        ld bc,$0FF0             ; y 15, x 240 (text row 20)
        call 8933               ; ROM: plot

        ld hl,msg_rom
        call print
        ld bc,1234
        call 6683               ; ROM: print number
        call newline

        ld hl,msg_page          ; what BASIC left in BANKM
        call print
        ld a,(BANKM)
        ld c,a
        ld b,0
        call 6683
        call newline

        ld hl,0
        add hl,sp               ; the stack must be below $8000
        bit 7,h
        ld hl,msg_sp
        call z,print
        call newline

        ld a,$11                ; bank 1
        call page
        ld a,$A1
        ld ($C000),a
        ld a,$13                ; bank 3
        call page
        ld a,$A3
        ld ($C000),a
        ld a,$11
        call page
        ld a,($C000)
        push af
        ld a,$10
        call page
        pop af
        cp $A1
        ld hl,msg_bank
        call z,print
        call newline

        xor a                   ; AY register 0: write 252, read it back
        ld bc,AY_SEL
        out (c),a
        ld b,$BF
        ld a,252
        out (c),a
        ld b,$FF
        in a,(c)
        cp 252
        ld hl,msg_ay
        call z,print

        ld a,$17                ; bank 7 at $C000
        call page
        ld hl,$4000
        ld de,$C000
        ld bc,6912
        ldir                    ; copy the screen to the second screen
        ld hl,$D800+21*32
        ld de,$D800+21*32+1
        ld bc,31
        ld (hl),$10             ; red paper, only on the second screen
        ldir
        ld a,$18                ; bank 0 at $C000, show the second screen
        call page
wait:                           ; stay on the second screen until a key is pressed
        xor a
        in a,($FE)
        cpl
        and $1F
        jr z,wait
        ret

; A = value for port $7FFD
page:
        di
        ld (BANKM),a
        ld bc,$7FFD
        out (c),a
        ei
        ret

print:
        ld a,(hl)
        or a
        ret z
        rst 16
        inc hl
        jr print

newline:
        ld a,13
        rst 16
        ret

msg_rom:    defb "ROM OK ",0
msg_page:   defb "PAGE ",0
msg_sp:     defb "SP OK",0
msg_bank:   defb "BANK OK",0
msg_ay:     defb "AY OK",0

        END 0x8000
