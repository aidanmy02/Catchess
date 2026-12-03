; Global Constants
NULL EQU 0
FALSE EQU 0
TRUE EQU 1

; Dimensions of board
NUM_ROWS EQU 8
NUM_COLS EQU 8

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

; CheckProc Codes
CP_CHECKSTATUS	EQU		0
CP_KINGPOS		EQU		1
CP_TRACKEDMOVE	EQU		2
CP_KINGCHECKED	EQU		3
CP_DISCOVERY	EQU		4
CP_BLOCK		EQU		5

; Move result types
MV_OFF			EQU 0		; Piece moves onto square, Highlight			
MV_ON			EQU 1		; Piece moves off square,  Unhighlight
MV_CHECK		EQU 2
MV_CHECKMATE	EQU 3
BP_MOVE			EQU 3
MP_MOVE			EQU 0

; Tracked move codes
TM_FWD2			EQU		0	; Pawn moved forward 2
TM_QSROOK		EQU		1	; Queenside rook moved
TM_KSROOK		EQU		2	; Kingside rook moved
TM_KMOVE		EQU		3	; King moved

; Increments for movement
HPOS	EQU		0001h		; horizontal inc
HNEG	EQU		00FFh		; horizontal dec
VPOS	EQU		0100h		; vertical inc
VNEG	EQU		0FF00h		; vertical dec
FPOS	EQU		0101h		; diagonal positive slope forward (along increasing x)
FNEG	EQU		0FF01h		; diagonal negative slope forward (along increasing x)
BPOS	EQU		0FFFFh		; diagonal positive slope backward (along decreasing x)
BNEG	EQU		01FFh		; diagonal negative slope backward (along decreasing x)