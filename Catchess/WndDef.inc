; Constants
SQRLEN EQU 60
NUM_IMGS EQU 12

; Colors
COLOR_WHITE EQU 0FFCFCFh
COLOR_BLACK EQU 292817h
COLOR_TRANS EQU 0FFFFFFh
COLOR_HL EQU 03131A0h
COLOR_CHECKHL EQU 077342Eh
COLOR_CHECKMATEHL EQU 0FFFFFFh

; Color Codes
WHITE EQU 0
BLACK EQU 1
CLICKHL EQU 2
CHECKHL EQU 3
CHECKMATEHL EQU 4

; Data for bitmap images of pieces
; Codes for piece array offsets
IMG_WP EQU 1
IMG_WR EQU 2
IMG_WN EQU 3
IMG_WB EQU 4
IMG_WQ EQU 5
IMG_WK EQU 6
IMG_BP EQU 7
IMG_BR EQU 8
IMG_BN EQU 9
IMG_BB EQU 10
IMG_BQ EQU 11
IMG_BK EQU 12

.data
; Piece BMP Images Paths
imgPath BYTE "Pieces\white_pawn.bmp", 0
		BYTE "Pieces\white_rook.bmp", 0
		BYTE "Pieces\white_knight.bmp", 0
		BYTE "Pieces\white_bishop.bmp", 0
		BYTE "Pieces\white_queen.bmp", 0
		BYTE "Pieces\white_king.bmp", 0
		BYTE "Pieces\black_pawn.bmp", 0
		BYTE "Pieces\black_rook.bmp", 0
		BYTE "Pieces\black_knight.bmp", 0
		BYTE "Pieces\black_bishop.bmp", 0
		BYTE "Pieces\black_queen.bmp", 0
		BYTE "Pieces\black_king.bmp", 0