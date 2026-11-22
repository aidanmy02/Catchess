; Constants
SQRLEN EQU 60
SQR_LEN EQU 60
NUM_ROWS EQU 8
NUM_COLS EQU 8
NUM_IMGS EQU 12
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

; WNDCLASSEXA Codes
COLOR_WINDOW EQU 5		; hbrBackground		; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-getsyscolor

; LoadCursorA Codes
IDC_ARROW EQU 32512		; lpCursorName		; Source: https://learn.microsoft.com/en-us/windows/win32/menurc/about-cursors

; CreateWindowExA Codes
WS_OVERLAPPEDWINDOW EQU 00CF0000h	; style		; Source: https://learn.microsoft.com/en-us/windows/win32/winmsg/window-styles
CW_USEDEFAULT EQU 80000000h			; x, y		; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-createmdiwindowa

; LoadImageA Codes
IMAGE_BITMAP EQU 0		; uType				; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-copyimage
LR_LOADFROMFILE EQU 10h	; fuLoad			; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-loadimagea

; Window event codes
; Sources:	https://learn.microsoft.com/en-us/windows/win32/inputdev/wm-lbuttondown
;			https://learn.microsoft.com/en-us/windows/win32/learnwin32/mouse-clicks
WM_LBUTTONDOWN EQU 0201h

.data
; RECT struct used for painting; initialized to default size
updateRect	RECT <	0,\						; left
					0,\						; top
					SQR_LEN * NUM_ROWS,\	; right
					SQR_LEN * NUM_COLS	>	; bottom

; Brush handles
hWhiteBr		DWORD	?
hBlackBr		DWORD	?
hHLBr			DWORD	?
hCheckHLBr		DWORD	?
hCheckMateHLBr	DWORD	?

; Handles for pieces' device contexts
hPieceDC DWORD NUM_IMGS DUP(0)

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
		