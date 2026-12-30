; Software Sprite Export
; Size: 16×16 (2x2 chars)
; Frames: 1
; Pre-shifts: 8 (0-7 pixels)
; Layout: a pixel row at a time, 3 mask/sprite pairs per row
; Mask: Interleaved (mask, sprite pairs)
; A 0 bit in the mask clears the screen: under the sprite and a one pixel outline.

alien_frame0_shift0:
    defb $e3, $00, $c7, $00, $ff, $00
    defb $e1, $08, $87, $10, $ff, $00
    defb $e0, $04, $07, $20, $ff, $00
    defb $c0, $0f, $03, $f0, $ff, $00
    defb $80, $1f, $01, $f8, $ff, $00
    defb $80, $3b, $01, $dc, $ff, $00
    defb $00, $39, $00, $9c, $ff, $00
    defb $00, $7f, $00, $fe, $ff, $00
    defb $00, $6f, $00, $f6, $ff, $00
    defb $00, $6f, $00, $f6, $ff, $00
    defb $00, $28, $00, $14, $ff, $00
    defb $80, $24, $01, $24, $ff, $00
    defb $80, $06, $01, $60, $ff, $00
    defb $f0, $00, $0f, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frame0_shift1:
    defb $f1, $00, $e3, $00, $ff, $00
    defb $f0, $04, $c3, $08, $ff, $00
    defb $f0, $02, $03, $10, $ff, $00
    defb $e0, $07, $01, $f8, $ff, $00
    defb $c0, $0f, $00, $fc, $ff, $00
    defb $c0, $1d, $00, $ee, $ff, $00
    defb $80, $1c, $00, $ce, $7f, $00
    defb $80, $3f, $00, $ff, $7f, $00
    defb $80, $37, $00, $fb, $7f, $00
    defb $80, $37, $00, $fb, $7f, $00
    defb $80, $14, $00, $0a, $7f, $00
    defb $c0, $12, $00, $12, $ff, $00
    defb $c0, $03, $00, $30, $ff, $00
    defb $f8, $00, $07, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frame0_shift2:
    defb $f8, $00, $f1, $00, $ff, $00
    defb $f8, $02, $61, $04, $ff, $00
    defb $f8, $01, $01, $08, $ff, $00
    defb $f0, $03, $00, $fc, $ff, $00
    defb $e0, $07, $00, $fe, $7f, $00
    defb $e0, $0e, $00, $f7, $7f, $00
    defb $c0, $0e, $00, $67, $3f, $00
    defb $c0, $1f, $00, $ff, $3f, $80
    defb $c0, $1b, $00, $fd, $3f, $80
    defb $c0, $1b, $00, $fd, $3f, $80
    defb $c0, $0a, $00, $05, $3f, $00
    defb $e0, $09, $00, $09, $7f, $00
    defb $e0, $01, $00, $98, $7f, $00
    defb $fc, $00, $03, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frame0_shift3:
    defb $fc, $00, $78, $00, $ff, $00
    defb $fc, $01, $30, $02, $ff, $00
    defb $fc, $00, $00, $84, $ff, $00
    defb $f8, $01, $00, $fe, $7f, $00
    defb $f0, $03, $00, $ff, $3f, $00
    defb $f0, $07, $00, $7b, $3f, $80
    defb $e0, $07, $00, $33, $1f, $80
    defb $e0, $0f, $00, $ff, $1f, $c0
    defb $e0, $0d, $00, $fe, $1f, $c0
    defb $e0, $0d, $00, $fe, $1f, $c0
    defb $e0, $05, $00, $02, $1f, $80
    defb $f0, $04, $00, $84, $3f, $80
    defb $f0, $00, $00, $cc, $3f, $00
    defb $fe, $00, $01, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frame0_shift4:
    defb $fe, $00, $3c, $00, $7f, $00
    defb $fe, $00, $18, $81, $7f, $00
    defb $fe, $00, $00, $42, $7f, $00
    defb $fc, $00, $00, $ff, $3f, $00
    defb $f8, $01, $00, $ff, $1f, $80
    defb $f8, $03, $00, $bd, $1f, $c0
    defb $f0, $03, $00, $99, $0f, $c0
    defb $f0, $07, $00, $ff, $0f, $e0
    defb $f0, $06, $00, $ff, $0f, $60
    defb $f0, $06, $00, $ff, $0f, $60
    defb $f0, $02, $00, $81, $0f, $40
    defb $f8, $02, $00, $42, $1f, $40
    defb $f8, $00, $00, $66, $1f, $00
    defb $ff, $00, $00, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frame0_shift5:
    defb $ff, $00, $1e, $00, $3f, $00
    defb $ff, $00, $0c, $40, $3f, $80
    defb $ff, $00, $00, $21, $3f, $00
    defb $fe, $00, $00, $7f, $1f, $80
    defb $fc, $00, $00, $ff, $0f, $c0
    defb $fc, $01, $00, $de, $0f, $e0
    defb $f8, $01, $00, $cc, $07, $e0
    defb $f8, $03, $00, $ff, $07, $f0
    defb $f8, $03, $00, $7f, $07, $b0
    defb $f8, $03, $00, $7f, $07, $b0
    defb $f8, $01, $00, $40, $07, $a0
    defb $fc, $01, $00, $21, $0f, $20
    defb $fc, $00, $00, $33, $0f, $00
    defb $ff, $00, $80, $00, $7f, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frame0_shift6:
    defb $ff, $00, $8f, $00, $1f, $00
    defb $ff, $00, $86, $20, $1f, $40
    defb $ff, $00, $80, $10, $1f, $80
    defb $ff, $00, $00, $3f, $0f, $c0
    defb $fe, $00, $00, $7f, $07, $e0
    defb $fe, $00, $00, $ef, $07, $70
    defb $fc, $00, $00, $e6, $03, $70
    defb $fc, $01, $00, $ff, $03, $f8
    defb $fc, $01, $00, $bf, $03, $d8
    defb $fc, $01, $00, $bf, $03, $d8
    defb $fc, $00, $00, $a0, $03, $50
    defb $fe, $00, $00, $90, $07, $90
    defb $fe, $00, $00, $19, $07, $80
    defb $ff, $00, $c0, $00, $3f, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frame0_shift7:
    defb $ff, $00, $c7, $00, $8f, $00
    defb $ff, $00, $c3, $10, $0f, $20
    defb $ff, $00, $c0, $08, $0f, $40
    defb $ff, $00, $80, $1f, $07, $e0
    defb $ff, $00, $00, $3f, $03, $f0
    defb $ff, $00, $00, $77, $03, $b8
    defb $fe, $00, $00, $73, $01, $38
    defb $fe, $00, $00, $ff, $01, $fc
    defb $fe, $00, $00, $df, $01, $ec
    defb $fe, $00, $00, $df, $01, $ec
    defb $fe, $00, $00, $50, $01, $28
    defb $ff, $00, $00, $48, $03, $48
    defb $ff, $00, $00, $0c, $03, $c0
    defb $ff, $00, $e0, $00, $1f, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

alien_frames:
    defw alien_frame0_shift0
alien_frame_count: equ 1

alien_frame0_shifts:
    defw alien_frame0_shift0
    defw alien_frame0_shift1
    defw alien_frame0_shift2
    defw alien_frame0_shift3
    defw alien_frame0_shift4
    defw alien_frame0_shift5
    defw alien_frame0_shift6
    defw alien_frame0_shift7

alien_attr:
    defb $44, $44
    defb $44, $44
