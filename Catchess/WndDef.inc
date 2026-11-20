; Constants
SQRLEN EQU 60
NUM_IMGS EQU 12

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