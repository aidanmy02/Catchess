; Struct definitions
; Initial layout of board
BOARDSTRUCT STRUCT
	_a BYTE WROOK,	WPAWN,	0,	0,	0,	0,	BPAWN,	BROOK
	_b BYTE WKNIGHT,WPAWN,	0,	0,	0,	0,	BPAWN,	BKNIGHT
	_c BYTE WBISHOP,WPAWN,	0,	0,	0,	0,	BPAWN,	BBISHOP
	_d BYTE WQUEEN,	WPAWN,	0,	0,	0,	0,	BPAWN,	BQUEEN
	_e BYTE WKING,	WPAWN,	0,	0,	0,	0,	BPAWN,	BKING
	_f BYTE WBISHOP,WPAWN,	0,	0,	0,	0,	BPAWN,	BBISHOP
	_g BYTE WKNIGHT,WPAWN,	0,	0,	0,	0,	BPAWN,	BKNIGHT
	_h BYTE WROOK,	WPAWN,	0,	0,	0,	0,	BPAWN,	BROOK
BOARDSTRUCT ENDS

; Coordinate structure for board coordinates
BOARDCOORD STRUCT
	x BYTE ?
	y BYTE ?
BOARDCOORD ENDS

; For passing messages
BOARDMSG STRUCT
	uMsg DWORD ?
	curCoord	BOARDCOORD <>
	prevCoord	BOARDCOORD <>
	curPc		BYTE		?	; pieces
	prevPc		BYTE		?	;
	mv BYTE ?					; kind of move
BOARDMSG ENDS

; Size of structs
sizeBoardMsg EQU SIZEOF BOARDMSG

; For passing messages
EXTERNDEF boardAdapt:BOARDMSG