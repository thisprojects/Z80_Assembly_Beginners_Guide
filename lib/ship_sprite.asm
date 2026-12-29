; Software Sprite Export
; Size: 16×16 (2x2 chars)
; Frames: 1
; Pre-shifts: 8 (0-7 pixels)
; Layout: a pixel row at a time, 3 bytes per row

ship_frame0_shift0:
    defb $01, $80, $00
    defb $01, $80, $00
    defb $03, $c0, $00
    defb $02, $40, $00
    defb $06, $60, $00
    defb $07, $e0, $00
    defb $0f, $f0, $00
    defb $1b, $d8, $00
    defb $3b, $dc, $00
    defb $7b, $de, $00
    defb $ff, $ff, $00
    defb $fd, $bf, $00
    defb $cf, $f3, $00
    defb $86, $61, $00
    defb $04, $20, $00
    defb $0a, $50, $00

ship_frame0_shift1:
    defb $00, $c0, $00
    defb $00, $c0, $00
    defb $01, $e0, $00
    defb $01, $20, $00
    defb $03, $30, $00
    defb $03, $f0, $00
    defb $07, $f8, $00
    defb $0d, $ec, $00
    defb $1d, $ee, $00
    defb $3d, $ef, $00
    defb $7f, $ff, $80
    defb $7e, $df, $80
    defb $67, $f9, $80
    defb $43, $30, $80
    defb $02, $10, $00
    defb $05, $28, $00

ship_frame0_shift2:
    defb $00, $60, $00
    defb $00, $60, $00
    defb $00, $f0, $00
    defb $00, $90, $00
    defb $01, $98, $00
    defb $01, $f8, $00
    defb $03, $fc, $00
    defb $06, $f6, $00
    defb $0e, $f7, $00
    defb $1e, $f7, $80
    defb $3f, $ff, $c0
    defb $3f, $6f, $c0
    defb $33, $fc, $c0
    defb $21, $98, $40
    defb $01, $08, $00
    defb $02, $94, $00

ship_frame0_shift3:
    defb $00, $30, $00
    defb $00, $30, $00
    defb $00, $78, $00
    defb $00, $48, $00
    defb $00, $cc, $00
    defb $00, $fc, $00
    defb $01, $fe, $00
    defb $03, $7b, $00
    defb $07, $7b, $80
    defb $0f, $7b, $c0
    defb $1f, $ff, $e0
    defb $1f, $b7, $e0
    defb $19, $fe, $60
    defb $10, $cc, $20
    defb $00, $84, $00
    defb $01, $4a, $00

ship_frame0_shift4:
    defb $00, $18, $00
    defb $00, $18, $00
    defb $00, $3c, $00
    defb $00, $24, $00
    defb $00, $66, $00
    defb $00, $7e, $00
    defb $00, $ff, $00
    defb $01, $bd, $80
    defb $03, $bd, $c0
    defb $07, $bd, $e0
    defb $0f, $ff, $f0
    defb $0f, $db, $f0
    defb $0c, $ff, $30
    defb $08, $66, $10
    defb $00, $42, $00
    defb $00, $a5, $00

ship_frame0_shift5:
    defb $00, $0c, $00
    defb $00, $0c, $00
    defb $00, $1e, $00
    defb $00, $12, $00
    defb $00, $33, $00
    defb $00, $3f, $00
    defb $00, $7f, $80
    defb $00, $de, $c0
    defb $01, $de, $e0
    defb $03, $de, $f0
    defb $07, $ff, $f8
    defb $07, $ed, $f8
    defb $06, $7f, $98
    defb $04, $33, $08
    defb $00, $21, $00
    defb $00, $52, $80

ship_frame0_shift6:
    defb $00, $06, $00
    defb $00, $06, $00
    defb $00, $0f, $00
    defb $00, $09, $00
    defb $00, $19, $80
    defb $00, $1f, $80
    defb $00, $3f, $c0
    defb $00, $6f, $60
    defb $00, $ef, $70
    defb $01, $ef, $78
    defb $03, $ff, $fc
    defb $03, $f6, $fc
    defb $03, $3f, $cc
    defb $02, $19, $84
    defb $00, $10, $80
    defb $00, $29, $40

ship_frame0_shift7:
    defb $00, $03, $00
    defb $00, $03, $00
    defb $00, $07, $80
    defb $00, $04, $80
    defb $00, $0c, $c0
    defb $00, $0f, $c0
    defb $00, $1f, $e0
    defb $00, $37, $b0
    defb $00, $77, $b8
    defb $00, $f7, $bc
    defb $01, $ff, $fe
    defb $01, $fb, $7e
    defb $01, $9f, $e6
    defb $01, $0c, $c2
    defb $00, $08, $40
    defb $00, $14, $a0

ship_frames:
    defw ship_frame0_shift0
ship_frame_count: equ 1

ship_frame0_shifts:
    defw ship_frame0_shift0
    defw ship_frame0_shift1
    defw ship_frame0_shift2
    defw ship_frame0_shift3
    defw ship_frame0_shift4
    defw ship_frame0_shift5
    defw ship_frame0_shift6
    defw ship_frame0_shift7

ship_attr:
    defb $45, $45
    defb $45, $45
