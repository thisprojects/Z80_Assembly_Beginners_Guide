; Software Sprite Export
; Size: 16×16 (2x2 chars)
; Frames: 4
; Pre-shifts: 8 (0-7 pixels)
; Layout: a pixel row at a time, 3 mask/sprite pairs per row
; Mask: Interleaved (mask, sprite pairs)
; A 0 bit in the mask clears the screen: under the sprite and a one pixel outline.

fighter_frame0_shift0:
    defb $fc, $01, $3f, $80, $ff, $00
    defb $f8, $01, $1f, $80, $ff, $00
    defb $f8, $03, $1f, $c0, $ff, $00
    defb $f0, $02, $0f, $40, $ff, $00
    defb $f0, $06, $0f, $60, $ff, $00
    defb $e0, $07, $07, $e0, $ff, $00
    defb $c0, $0f, $03, $f0, $ff, $00
    defb $80, $1b, $01, $d8, $ff, $00
    defb $00, $3b, $00, $dc, $ff, $00
    defb $00, $7b, $00, $de, $ff, $00
    defb $00, $ff, $00, $ff, $ff, $00
    defb $00, $fd, $00, $bf, $ff, $00
    defb $00, $cf, $00, $f3, $ff, $00
    defb $00, $86, $00, $61, $ff, $00
    defb $20, $04, $04, $20, $ff, $00
    defb $e0, $0a, $07, $50, $ff, $00

fighter_frame0_shift1:
    defb $fe, $00, $1f, $c0, $ff, $00
    defb $fc, $00, $0f, $c0, $ff, $00
    defb $fc, $01, $0f, $e0, $ff, $00
    defb $f8, $01, $07, $20, $ff, $00
    defb $f8, $03, $07, $30, $ff, $00
    defb $f0, $03, $03, $f0, $ff, $00
    defb $e0, $07, $01, $f8, $ff, $00
    defb $c0, $0d, $00, $ec, $ff, $00
    defb $80, $1d, $00, $ee, $7f, $00
    defb $80, $3d, $00, $ef, $7f, $00
    defb $80, $7f, $00, $ff, $7f, $80
    defb $80, $7e, $00, $df, $7f, $80
    defb $80, $67, $00, $f9, $7f, $80
    defb $80, $43, $00, $30, $7f, $80
    defb $90, $02, $02, $10, $7f, $00
    defb $f0, $05, $03, $28, $ff, $00

fighter_frame0_shift2:
    defb $ff, $00, $0f, $60, $ff, $00
    defb $fe, $00, $07, $60, $ff, $00
    defb $fe, $00, $07, $f0, $ff, $00
    defb $fc, $00, $03, $90, $ff, $00
    defb $fc, $01, $03, $98, $ff, $00
    defb $f8, $01, $01, $f8, $ff, $00
    defb $f0, $03, $00, $fc, $ff, $00
    defb $e0, $06, $00, $f6, $7f, $00
    defb $c0, $0e, $00, $f7, $3f, $00
    defb $c0, $1e, $00, $f7, $3f, $80
    defb $c0, $3f, $00, $ff, $3f, $c0
    defb $c0, $3f, $00, $6f, $3f, $c0
    defb $c0, $33, $00, $fc, $3f, $c0
    defb $c0, $21, $00, $98, $3f, $40
    defb $c8, $01, $01, $08, $3f, $00
    defb $f8, $02, $01, $94, $ff, $00

fighter_frame0_shift3:
    defb $ff, $00, $87, $30, $ff, $00
    defb $ff, $00, $03, $30, $ff, $00
    defb $ff, $00, $03, $78, $ff, $00
    defb $fe, $00, $01, $48, $ff, $00
    defb $fe, $00, $01, $cc, $ff, $00
    defb $fc, $00, $00, $fc, $ff, $00
    defb $f8, $01, $00, $fe, $7f, $00
    defb $f0, $03, $00, $7b, $3f, $00
    defb $e0, $07, $00, $7b, $1f, $80
    defb $e0, $0f, $00, $7b, $1f, $c0
    defb $e0, $1f, $00, $ff, $1f, $e0
    defb $e0, $1f, $00, $b7, $1f, $e0
    defb $e0, $19, $00, $fe, $1f, $60
    defb $e0, $10, $00, $cc, $1f, $20
    defb $e4, $00, $00, $84, $9f, $00
    defb $fc, $01, $00, $4a, $ff, $00

fighter_frame0_shift4:
    defb $ff, $00, $c3, $18, $ff, $00
    defb $ff, $00, $81, $18, $ff, $00
    defb $ff, $00, $81, $3c, $ff, $00
    defb $ff, $00, $00, $24, $ff, $00
    defb $ff, $00, $00, $66, $ff, $00
    defb $fe, $00, $00, $7e, $7f, $00
    defb $fc, $00, $00, $ff, $3f, $00
    defb $f8, $01, $00, $bd, $1f, $80
    defb $f0, $03, $00, $bd, $0f, $c0
    defb $f0, $07, $00, $bd, $0f, $e0
    defb $f0, $0f, $00, $ff, $0f, $f0
    defb $f0, $0f, $00, $db, $0f, $f0
    defb $f0, $0c, $00, $ff, $0f, $30
    defb $f0, $08, $00, $66, $0f, $10
    defb $f2, $00, $00, $42, $4f, $00
    defb $fe, $00, $00, $a5, $7f, $00

fighter_frame0_shift5:
    defb $ff, $00, $e1, $0c, $ff, $00
    defb $ff, $00, $c0, $0c, $ff, $00
    defb $ff, $00, $c0, $1e, $ff, $00
    defb $ff, $00, $80, $12, $7f, $00
    defb $ff, $00, $80, $33, $7f, $00
    defb $ff, $00, $00, $3f, $3f, $00
    defb $fe, $00, $00, $7f, $1f, $80
    defb $fc, $00, $00, $de, $0f, $c0
    defb $f8, $01, $00, $de, $07, $e0
    defb $f8, $03, $00, $de, $07, $f0
    defb $f8, $07, $00, $ff, $07, $f8
    defb $f8, $07, $00, $ed, $07, $f8
    defb $f8, $06, $00, $7f, $07, $98
    defb $f8, $04, $00, $33, $07, $08
    defb $f9, $00, $00, $21, $27, $00
    defb $ff, $00, $00, $52, $3f, $80

fighter_frame0_shift6:
    defb $ff, $00, $f0, $06, $ff, $00
    defb $ff, $00, $e0, $06, $7f, $00
    defb $ff, $00, $e0, $0f, $7f, $00
    defb $ff, $00, $c0, $09, $3f, $00
    defb $ff, $00, $c0, $19, $3f, $80
    defb $ff, $00, $80, $1f, $1f, $80
    defb $ff, $00, $00, $3f, $0f, $c0
    defb $fe, $00, $00, $6f, $07, $60
    defb $fc, $00, $00, $ef, $03, $70
    defb $fc, $01, $00, $ef, $03, $78
    defb $fc, $03, $00, $ff, $03, $fc
    defb $fc, $03, $00, $f6, $03, $fc
    defb $fc, $03, $00, $3f, $03, $cc
    defb $fc, $02, $00, $19, $03, $84
    defb $fc, $00, $80, $10, $13, $80
    defb $ff, $00, $80, $29, $1f, $40

fighter_frame0_shift7:
    defb $ff, $00, $f8, $03, $7f, $00
    defb $ff, $00, $f0, $03, $3f, $00
    defb $ff, $00, $f0, $07, $3f, $80
    defb $ff, $00, $e0, $04, $1f, $80
    defb $ff, $00, $e0, $0c, $1f, $c0
    defb $ff, $00, $c0, $0f, $0f, $c0
    defb $ff, $00, $80, $1f, $07, $e0
    defb $ff, $00, $00, $37, $03, $b0
    defb $fe, $00, $00, $77, $01, $b8
    defb $fe, $00, $00, $f7, $01, $bc
    defb $fe, $01, $00, $ff, $01, $fe
    defb $fe, $01, $00, $fb, $01, $7e
    defb $fe, $01, $00, $9f, $01, $e6
    defb $fe, $01, $00, $0c, $01, $c2
    defb $fe, $00, $40, $08, $09, $40
    defb $ff, $00, $c0, $14, $0f, $a0

fighter_frame1_shift0:
    defb $fc, $01, $3f, $80, $ff, $00
    defb $f8, $01, $1f, $80, $ff, $00
    defb $f8, $03, $1f, $c0, $ff, $00
    defb $f0, $02, $0f, $40, $ff, $00
    defb $f0, $06, $0f, $60, $ff, $00
    defb $e0, $07, $07, $e0, $ff, $00
    defb $c0, $0f, $03, $f0, $ff, $00
    defb $80, $1b, $01, $d8, $ff, $00
    defb $00, $3b, $00, $dc, $ff, $00
    defb $00, $7b, $00, $de, $ff, $00
    defb $00, $ff, $00, $ff, $ff, $00
    defb $00, $fd, $00, $bf, $ff, $00
    defb $00, $cf, $00, $f3, $ff, $00
    defb $00, $86, $00, $61, $ff, $00
    defb $20, $0a, $04, $50, $ff, $00
    defb $e0, $04, $07, $20, $ff, $00

fighter_frame1_shift1:
    defb $fe, $00, $1f, $c0, $ff, $00
    defb $fc, $00, $0f, $c0, $ff, $00
    defb $fc, $01, $0f, $e0, $ff, $00
    defb $f8, $01, $07, $20, $ff, $00
    defb $f8, $03, $07, $30, $ff, $00
    defb $f0, $03, $03, $f0, $ff, $00
    defb $e0, $07, $01, $f8, $ff, $00
    defb $c0, $0d, $00, $ec, $ff, $00
    defb $80, $1d, $00, $ee, $7f, $00
    defb $80, $3d, $00, $ef, $7f, $00
    defb $80, $7f, $00, $ff, $7f, $80
    defb $80, $7e, $00, $df, $7f, $80
    defb $80, $67, $00, $f9, $7f, $80
    defb $80, $43, $00, $30, $7f, $80
    defb $90, $05, $02, $28, $7f, $00
    defb $f0, $02, $03, $10, $ff, $00

fighter_frame1_shift2:
    defb $ff, $00, $0f, $60, $ff, $00
    defb $fe, $00, $07, $60, $ff, $00
    defb $fe, $00, $07, $f0, $ff, $00
    defb $fc, $00, $03, $90, $ff, $00
    defb $fc, $01, $03, $98, $ff, $00
    defb $f8, $01, $01, $f8, $ff, $00
    defb $f0, $03, $00, $fc, $ff, $00
    defb $e0, $06, $00, $f6, $7f, $00
    defb $c0, $0e, $00, $f7, $3f, $00
    defb $c0, $1e, $00, $f7, $3f, $80
    defb $c0, $3f, $00, $ff, $3f, $c0
    defb $c0, $3f, $00, $6f, $3f, $c0
    defb $c0, $33, $00, $fc, $3f, $c0
    defb $c0, $21, $00, $98, $3f, $40
    defb $c8, $02, $01, $94, $3f, $00
    defb $f8, $01, $01, $08, $ff, $00

fighter_frame1_shift3:
    defb $ff, $00, $87, $30, $ff, $00
    defb $ff, $00, $03, $30, $ff, $00
    defb $ff, $00, $03, $78, $ff, $00
    defb $fe, $00, $01, $48, $ff, $00
    defb $fe, $00, $01, $cc, $ff, $00
    defb $fc, $00, $00, $fc, $ff, $00
    defb $f8, $01, $00, $fe, $7f, $00
    defb $f0, $03, $00, $7b, $3f, $00
    defb $e0, $07, $00, $7b, $1f, $80
    defb $e0, $0f, $00, $7b, $1f, $c0
    defb $e0, $1f, $00, $ff, $1f, $e0
    defb $e0, $1f, $00, $b7, $1f, $e0
    defb $e0, $19, $00, $fe, $1f, $60
    defb $e0, $10, $00, $cc, $1f, $20
    defb $e4, $01, $00, $4a, $9f, $00
    defb $fc, $00, $00, $84, $ff, $00

fighter_frame1_shift4:
    defb $ff, $00, $c3, $18, $ff, $00
    defb $ff, $00, $81, $18, $ff, $00
    defb $ff, $00, $81, $3c, $ff, $00
    defb $ff, $00, $00, $24, $ff, $00
    defb $ff, $00, $00, $66, $ff, $00
    defb $fe, $00, $00, $7e, $7f, $00
    defb $fc, $00, $00, $ff, $3f, $00
    defb $f8, $01, $00, $bd, $1f, $80
    defb $f0, $03, $00, $bd, $0f, $c0
    defb $f0, $07, $00, $bd, $0f, $e0
    defb $f0, $0f, $00, $ff, $0f, $f0
    defb $f0, $0f, $00, $db, $0f, $f0
    defb $f0, $0c, $00, $ff, $0f, $30
    defb $f0, $08, $00, $66, $0f, $10
    defb $f2, $00, $00, $a5, $4f, $00
    defb $fe, $00, $00, $42, $7f, $00

fighter_frame1_shift5:
    defb $ff, $00, $e1, $0c, $ff, $00
    defb $ff, $00, $c0, $0c, $ff, $00
    defb $ff, $00, $c0, $1e, $ff, $00
    defb $ff, $00, $80, $12, $7f, $00
    defb $ff, $00, $80, $33, $7f, $00
    defb $ff, $00, $00, $3f, $3f, $00
    defb $fe, $00, $00, $7f, $1f, $80
    defb $fc, $00, $00, $de, $0f, $c0
    defb $f8, $01, $00, $de, $07, $e0
    defb $f8, $03, $00, $de, $07, $f0
    defb $f8, $07, $00, $ff, $07, $f8
    defb $f8, $07, $00, $ed, $07, $f8
    defb $f8, $06, $00, $7f, $07, $98
    defb $f8, $04, $00, $33, $07, $08
    defb $f9, $00, $00, $52, $27, $80
    defb $ff, $00, $00, $21, $3f, $00

fighter_frame1_shift6:
    defb $ff, $00, $f0, $06, $ff, $00
    defb $ff, $00, $e0, $06, $7f, $00
    defb $ff, $00, $e0, $0f, $7f, $00
    defb $ff, $00, $c0, $09, $3f, $00
    defb $ff, $00, $c0, $19, $3f, $80
    defb $ff, $00, $80, $1f, $1f, $80
    defb $ff, $00, $00, $3f, $0f, $c0
    defb $fe, $00, $00, $6f, $07, $60
    defb $fc, $00, $00, $ef, $03, $70
    defb $fc, $01, $00, $ef, $03, $78
    defb $fc, $03, $00, $ff, $03, $fc
    defb $fc, $03, $00, $f6, $03, $fc
    defb $fc, $03, $00, $3f, $03, $cc
    defb $fc, $02, $00, $19, $03, $84
    defb $fc, $00, $80, $29, $13, $40
    defb $ff, $00, $80, $10, $1f, $80

fighter_frame1_shift7:
    defb $ff, $00, $f8, $03, $7f, $00
    defb $ff, $00, $f0, $03, $3f, $00
    defb $ff, $00, $f0, $07, $3f, $80
    defb $ff, $00, $e0, $04, $1f, $80
    defb $ff, $00, $e0, $0c, $1f, $c0
    defb $ff, $00, $c0, $0f, $0f, $c0
    defb $ff, $00, $80, $1f, $07, $e0
    defb $ff, $00, $00, $37, $03, $b0
    defb $fe, $00, $00, $77, $01, $b8
    defb $fe, $00, $00, $f7, $01, $bc
    defb $fe, $01, $00, $ff, $01, $fe
    defb $fe, $01, $00, $fb, $01, $7e
    defb $fe, $01, $00, $9f, $01, $e6
    defb $fe, $01, $00, $0c, $01, $c2
    defb $fe, $00, $40, $14, $09, $a0
    defb $ff, $00, $c0, $08, $0f, $40

fighter_frame2_shift0:
    defb $fc, $01, $3f, $80, $ff, $00
    defb $fc, $01, $1f, $80, $ff, $00
    defb $fc, $01, $1f, $c0, $ff, $00
    defb $f8, $01, $0f, $40, $ff, $00
    defb $f8, $03, $0f, $60, $ff, $00
    defb $f0, $03, $07, $e0, $ff, $00
    defb $f0, $07, $03, $f0, $ff, $00
    defb $e0, $05, $01, $d8, $ff, $00
    defb $e0, $0d, $00, $dc, $ff, $00
    defb $c0, $0d, $00, $de, $ff, $00
    defb $c0, $1f, $00, $ff, $ff, $00
    defb $c0, $1f, $00, $bf, $ff, $00
    defb $c0, $1f, $00, $f3, $ff, $00
    defb $c0, $13, $00, $61, $ff, $00
    defb $c0, $02, $04, $20, $ff, $00
    defb $f0, $05, $07, $50, $ff, $00

fighter_frame2_shift1:
    defb $fe, $00, $1f, $c0, $ff, $00
    defb $fe, $00, $0f, $c0, $ff, $00
    defb $fe, $00, $0f, $e0, $ff, $00
    defb $fc, $00, $07, $a0, $ff, $00
    defb $fc, $01, $07, $b0, $ff, $00
    defb $f8, $01, $03, $f0, $ff, $00
    defb $f8, $03, $01, $f8, $ff, $00
    defb $f0, $02, $00, $ec, $ff, $00
    defb $f0, $06, $00, $ee, $7f, $00
    defb $e0, $06, $00, $ef, $7f, $00
    defb $e0, $0f, $00, $ff, $7f, $80
    defb $e0, $0f, $00, $df, $7f, $80
    defb $e0, $0f, $00, $f9, $7f, $80
    defb $e0, $09, $00, $b0, $7f, $80
    defb $e0, $01, $02, $10, $7f, $00
    defb $f8, $02, $03, $a8, $ff, $00

fighter_frame2_shift2:
    defb $ff, $00, $0f, $60, $ff, $00
    defb $ff, $00, $07, $60, $ff, $00
    defb $ff, $00, $07, $70, $ff, $00
    defb $fe, $00, $03, $50, $ff, $00
    defb $fe, $00, $03, $d8, $ff, $00
    defb $fc, $00, $01, $f8, $ff, $00
    defb $fc, $01, $00, $fc, $ff, $00
    defb $f8, $01, $00, $76, $7f, $00
    defb $f8, $03, $00, $77, $3f, $00
    defb $f0, $03, $00, $77, $3f, $80
    defb $f0, $07, $00, $ff, $3f, $c0
    defb $f0, $07, $00, $ef, $3f, $c0
    defb $f0, $07, $00, $fc, $3f, $c0
    defb $f0, $04, $00, $d8, $3f, $40
    defb $f0, $00, $01, $88, $3f, $00
    defb $fc, $01, $01, $54, $ff, $00

fighter_frame2_shift3:
    defb $ff, $00, $87, $30, $ff, $00
    defb $ff, $00, $83, $30, $ff, $00
    defb $ff, $00, $83, $38, $ff, $00
    defb $ff, $00, $01, $28, $ff, $00
    defb $ff, $00, $01, $6c, $ff, $00
    defb $fe, $00, $00, $7c, $ff, $00
    defb $fe, $00, $00, $fe, $7f, $00
    defb $fc, $00, $00, $bb, $3f, $00
    defb $fc, $01, $00, $bb, $1f, $80
    defb $f8, $01, $00, $bb, $1f, $c0
    defb $f8, $03, $00, $ff, $1f, $e0
    defb $f8, $03, $00, $f7, $1f, $e0
    defb $f8, $03, $00, $fe, $1f, $60
    defb $f8, $02, $00, $6c, $1f, $20
    defb $f8, $00, $00, $44, $9f, $00
    defb $fe, $00, $00, $aa, $ff, $00

fighter_frame2_shift4:
    defb $ff, $00, $c3, $18, $ff, $00
    defb $ff, $00, $c1, $18, $ff, $00
    defb $ff, $00, $c1, $1c, $ff, $00
    defb $ff, $00, $80, $14, $ff, $00
    defb $ff, $00, $80, $36, $ff, $00
    defb $ff, $00, $00, $3e, $7f, $00
    defb $ff, $00, $00, $7f, $3f, $00
    defb $fe, $00, $00, $5d, $1f, $80
    defb $fe, $00, $00, $dd, $0f, $c0
    defb $fc, $00, $00, $dd, $0f, $e0
    defb $fc, $01, $00, $ff, $0f, $f0
    defb $fc, $01, $00, $fb, $0f, $f0
    defb $fc, $01, $00, $ff, $0f, $30
    defb $fc, $01, $00, $36, $0f, $10
    defb $fc, $00, $00, $22, $4f, $00
    defb $ff, $00, $00, $55, $7f, $00

fighter_frame2_shift5:
    defb $ff, $00, $e1, $0c, $ff, $00
    defb $ff, $00, $e0, $0c, $ff, $00
    defb $ff, $00, $e0, $0e, $ff, $00
    defb $ff, $00, $c0, $0a, $7f, $00
    defb $ff, $00, $c0, $1b, $7f, $00
    defb $ff, $00, $80, $1f, $3f, $00
    defb $ff, $00, $80, $3f, $1f, $80
    defb $ff, $00, $00, $2e, $0f, $c0
    defb $ff, $00, $00, $6e, $07, $e0
    defb $fe, $00, $00, $6e, $07, $f0
    defb $fe, $00, $00, $ff, $07, $f8
    defb $fe, $00, $00, $fd, $07, $f8
    defb $fe, $00, $00, $ff, $07, $98
    defb $fe, $00, $00, $9b, $07, $08
    defb $fe, $00, $00, $11, $27, $00
    defb $ff, $00, $80, $2a, $3f, $80

fighter_frame2_shift6:
    defb $ff, $00, $f0, $06, $ff, $00
    defb $ff, $00, $f0, $06, $7f, $00
    defb $ff, $00, $f0, $07, $7f, $00
    defb $ff, $00, $e0, $05, $3f, $00
    defb $ff, $00, $e0, $0d, $3f, $80
    defb $ff, $00, $c0, $0f, $1f, $80
    defb $ff, $00, $c0, $1f, $0f, $c0
    defb $ff, $00, $80, $17, $07, $60
    defb $ff, $00, $80, $37, $03, $70
    defb $ff, $00, $00, $37, $03, $78
    defb $ff, $00, $00, $7f, $03, $fc
    defb $ff, $00, $00, $7e, $03, $fc
    defb $ff, $00, $00, $7f, $03, $cc
    defb $ff, $00, $00, $4d, $03, $84
    defb $ff, $00, $00, $08, $13, $80
    defb $ff, $00, $c0, $15, $1f, $40

fighter_frame2_shift7:
    defb $ff, $00, $f8, $03, $7f, $00
    defb $ff, $00, $f8, $03, $3f, $00
    defb $ff, $00, $f8, $03, $3f, $80
    defb $ff, $00, $f0, $02, $1f, $80
    defb $ff, $00, $f0, $06, $1f, $c0
    defb $ff, $00, $e0, $07, $0f, $c0
    defb $ff, $00, $e0, $0f, $07, $e0
    defb $ff, $00, $c0, $0b, $03, $b0
    defb $ff, $00, $c0, $1b, $01, $b8
    defb $ff, $00, $80, $1b, $01, $bc
    defb $ff, $00, $80, $3f, $01, $fe
    defb $ff, $00, $80, $3f, $01, $7e
    defb $ff, $00, $80, $3f, $01, $e6
    defb $ff, $00, $80, $26, $01, $c2
    defb $ff, $00, $80, $04, $09, $40
    defb $ff, $00, $e0, $0a, $0f, $a0

fighter_frame3_shift0:
    defb $fc, $01, $3f, $80, $ff, $00
    defb $f8, $01, $3f, $80, $ff, $00
    defb $f8, $03, $3f, $80, $ff, $00
    defb $f0, $02, $1f, $80, $ff, $00
    defb $f0, $06, $1f, $c0, $ff, $00
    defb $e0, $07, $0f, $c0, $ff, $00
    defb $c0, $0f, $0f, $e0, $ff, $00
    defb $80, $1b, $07, $a0, $ff, $00
    defb $00, $3b, $07, $b0, $ff, $00
    defb $00, $7b, $03, $b0, $ff, $00
    defb $00, $ff, $03, $f8, $ff, $00
    defb $00, $fd, $03, $f8, $ff, $00
    defb $00, $cf, $03, $f8, $ff, $00
    defb $00, $86, $03, $c8, $ff, $00
    defb $20, $04, $03, $40, $ff, $00
    defb $e0, $0a, $0f, $a0, $ff, $00

fighter_frame3_shift1:
    defb $fe, $00, $1f, $c0, $ff, $00
    defb $fc, $00, $1f, $c0, $ff, $00
    defb $fc, $01, $1f, $c0, $ff, $00
    defb $f8, $01, $0f, $40, $ff, $00
    defb $f8, $03, $0f, $60, $ff, $00
    defb $f0, $03, $07, $e0, $ff, $00
    defb $e0, $07, $07, $f0, $ff, $00
    defb $c0, $0d, $03, $d0, $ff, $00
    defb $80, $1d, $03, $d8, $ff, $00
    defb $80, $3d, $01, $d8, $ff, $00
    defb $80, $7f, $01, $fc, $ff, $00
    defb $80, $7e, $01, $fc, $ff, $00
    defb $80, $67, $01, $fc, $ff, $00
    defb $80, $43, $01, $64, $ff, $00
    defb $90, $02, $01, $20, $ff, $00
    defb $f0, $05, $07, $50, $ff, $00

fighter_frame3_shift2:
    defb $ff, $00, $0f, $60, $ff, $00
    defb $fe, $00, $0f, $60, $ff, $00
    defb $fe, $00, $0f, $e0, $ff, $00
    defb $fc, $00, $07, $a0, $ff, $00
    defb $fc, $01, $07, $b0, $ff, $00
    defb $f8, $01, $03, $f0, $ff, $00
    defb $f0, $03, $03, $f8, $ff, $00
    defb $e0, $06, $01, $e8, $ff, $00
    defb $c0, $0e, $01, $ec, $ff, $00
    defb $c0, $1e, $00, $ec, $ff, $00
    defb $c0, $3f, $00, $fe, $ff, $00
    defb $c0, $3f, $00, $7e, $ff, $00
    defb $c0, $33, $00, $fe, $ff, $00
    defb $c0, $21, $00, $b2, $ff, $00
    defb $c8, $01, $00, $10, $ff, $00
    defb $f8, $02, $03, $a8, $ff, $00

fighter_frame3_shift3:
    defb $ff, $00, $87, $30, $ff, $00
    defb $ff, $00, $07, $30, $ff, $00
    defb $ff, $00, $07, $70, $ff, $00
    defb $fe, $00, $03, $50, $ff, $00
    defb $fe, $00, $03, $d8, $ff, $00
    defb $fc, $00, $01, $f8, $ff, $00
    defb $f8, $01, $01, $fc, $ff, $00
    defb $f0, $03, $00, $74, $ff, $00
    defb $e0, $07, $00, $76, $ff, $00
    defb $e0, $0f, $00, $76, $7f, $00
    defb $e0, $1f, $00, $ff, $7f, $00
    defb $e0, $1f, $00, $bf, $7f, $00
    defb $e0, $19, $00, $ff, $7f, $00
    defb $e0, $10, $00, $d9, $7f, $00
    defb $e4, $00, $00, $88, $7f, $00
    defb $fc, $01, $01, $54, $ff, $00

fighter_frame3_shift4:
    defb $ff, $00, $c3, $18, $ff, $00
    defb $ff, $00, $83, $18, $ff, $00
    defb $ff, $00, $83, $38, $ff, $00
    defb $ff, $00, $01, $28, $ff, $00
    defb $ff, $00, $01, $6c, $ff, $00
    defb $fe, $00, $00, $7c, $ff, $00
    defb $fc, $00, $00, $fe, $ff, $00
    defb $f8, $01, $00, $ba, $7f, $00
    defb $f0, $03, $00, $bb, $7f, $00
    defb $f0, $07, $00, $bb, $3f, $00
    defb $f0, $0f, $00, $ff, $3f, $80
    defb $f0, $0f, $00, $df, $3f, $80
    defb $f0, $0c, $00, $ff, $3f, $80
    defb $f0, $08, $00, $6c, $3f, $80
    defb $f2, $00, $00, $44, $3f, $00
    defb $fe, $00, $00, $aa, $ff, $00

fighter_frame3_shift5:
    defb $ff, $00, $e1, $0c, $ff, $00
    defb $ff, $00, $c1, $0c, $ff, $00
    defb $ff, $00, $c1, $1c, $ff, $00
    defb $ff, $00, $80, $14, $ff, $00
    defb $ff, $00, $80, $36, $ff, $00
    defb $ff, $00, $00, $3e, $7f, $00
    defb $fe, $00, $00, $7f, $7f, $00
    defb $fc, $00, $00, $dd, $3f, $00
    defb $f8, $01, $00, $dd, $3f, $80
    defb $f8, $03, $00, $dd, $1f, $80
    defb $f8, $07, $00, $ff, $1f, $c0
    defb $f8, $07, $00, $ef, $1f, $c0
    defb $f8, $06, $00, $7f, $1f, $c0
    defb $f8, $04, $00, $36, $1f, $40
    defb $f9, $00, $00, $22, $1f, $00
    defb $ff, $00, $00, $55, $7f, $00

fighter_frame3_shift6:
    defb $ff, $00, $f0, $06, $ff, $00
    defb $ff, $00, $e0, $06, $ff, $00
    defb $ff, $00, $e0, $0e, $ff, $00
    defb $ff, $00, $c0, $0a, $7f, $00
    defb $ff, $00, $c0, $1b, $7f, $00
    defb $ff, $00, $80, $1f, $3f, $00
    defb $ff, $00, $00, $3f, $3f, $80
    defb $fe, $00, $00, $6e, $1f, $80
    defb $fc, $00, $00, $ee, $1f, $c0
    defb $fc, $01, $00, $ee, $0f, $c0
    defb $fc, $03, $00, $ff, $0f, $e0
    defb $fc, $03, $00, $f7, $0f, $e0
    defb $fc, $03, $00, $3f, $0f, $e0
    defb $fc, $02, $00, $1b, $0f, $20
    defb $fc, $00, $80, $11, $0f, $00
    defb $ff, $00, $80, $2a, $3f, $80

fighter_frame3_shift7:
    defb $ff, $00, $f8, $03, $7f, $00
    defb $ff, $00, $f0, $03, $7f, $00
    defb $ff, $00, $f0, $07, $7f, $00
    defb $ff, $00, $e0, $05, $3f, $00
    defb $ff, $00, $e0, $0d, $3f, $80
    defb $ff, $00, $c0, $0f, $1f, $80
    defb $ff, $00, $80, $1f, $1f, $c0
    defb $ff, $00, $00, $37, $0f, $40
    defb $fe, $00, $00, $77, $0f, $60
    defb $fe, $00, $00, $f7, $07, $60
    defb $fe, $01, $00, $ff, $07, $f0
    defb $fe, $01, $00, $fb, $07, $f0
    defb $fe, $01, $00, $9f, $07, $f0
    defb $fe, $01, $00, $0d, $07, $90
    defb $fe, $00, $40, $08, $07, $80
    defb $ff, $00, $c0, $15, $1f, $40

fighter_frames:
    defw fighter_frame0_shift0
    defw fighter_frame1_shift0
    defw fighter_frame2_shift0
    defw fighter_frame3_shift0
fighter_frame_count: equ 4

fighter_frame0_shifts:
    defw fighter_frame0_shift0
    defw fighter_frame0_shift1
    defw fighter_frame0_shift2
    defw fighter_frame0_shift3
    defw fighter_frame0_shift4
    defw fighter_frame0_shift5
    defw fighter_frame0_shift6
    defw fighter_frame0_shift7
fighter_frame1_shifts:
    defw fighter_frame1_shift0
    defw fighter_frame1_shift1
    defw fighter_frame1_shift2
    defw fighter_frame1_shift3
    defw fighter_frame1_shift4
    defw fighter_frame1_shift5
    defw fighter_frame1_shift6
    defw fighter_frame1_shift7
fighter_frame2_shifts:
    defw fighter_frame2_shift0
    defw fighter_frame2_shift1
    defw fighter_frame2_shift2
    defw fighter_frame2_shift3
    defw fighter_frame2_shift4
    defw fighter_frame2_shift5
    defw fighter_frame2_shift6
    defw fighter_frame2_shift7
fighter_frame3_shifts:
    defw fighter_frame3_shift0
    defw fighter_frame3_shift1
    defw fighter_frame3_shift2
    defw fighter_frame3_shift3
    defw fighter_frame3_shift4
    defw fighter_frame3_shift5
    defw fighter_frame3_shift6
    defw fighter_frame3_shift7

fighter_attr:
    defb $45, $45
    defb $45, $45
