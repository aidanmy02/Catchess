; Global Constants
NULL EQU 0
FALSE EQU 0
TRUE EQU 1

; Piece Codes
WPAWN EQU 'P'
WROOK EQU 'R'
WKNIGHT EQU 'N'
WBISHOP EQU 'B'
WQUEEN EQU 'Q'
WKING EQU 'K'
BPAWN EQU 'p'
BROOK EQU 'r'
BKNIGHT EQU 'n'
BBISHOP EQU 'b'
BQUEEN EQU 'q'
BKING EQU 'k'

; Move result types
MV_OFF			EQU 0		; Piece moves onto square, Highlight			
MV_ON			EQU 1		; Piece moves off square,  Unhighlight
MV_CHECK		EQU 2
MV_CHECKMATE	EQU 3
BP_MOVE			EQU 3
MP_MOVE			EQU 0

; Tracked move codes
TM_QSROOK		EQU		0	; Queenside rook moved
TM_KSROOK		EQU		1	; Kingside rook moved
TM_FWD2			EQU		2	; Pawn moved forward 2