INCLUDE ChessMacros.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE Error.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE AdapterDef.inc
PUBLIC hPieceDC
PUBLIC OldWndProc
PUBLIC PaintSquare
PUBLIC PaintPiece
PUBLIC LClickHandler
OldWndProc PROTO, wpHWnd:DWORD, wpUMsg:DWORD, wpWParam:DWORD, wpLParam:DWORD
EXTERN BoardAdapter:PROTO
EXTERNDEF curHL:MOVESTRUCT
EXTERNDEF prevHL:MOVESTRUCT
EXTERN wndPass:WNDMSG

.data?
; Window Attributes
hWndMain DWORD ?		; From CreateWindowExA
hdc DWORD ?				; From GetDC
pid DWORD ?


.data
; Params for WNDCLASSEXA Struct
className BYTE "Wnd",0

sqrLen EQU 60

; Initialize PAINTSTRUCT
paintParam PAINTSTRUCT <>

; Params for GetMessage
PUBLIC msg
msg MSGSTRUCT <>

; Number of different piece types
numPieceTypes EQU 12

; WNDMSG Structs
paint WNDMSG <>

; POINT structs
curClick	POINT	<>
prevClick	POINT	<-1, -1>		; Initialize to impossible point

; Booleans
isPrevHL	BYTE	FALSE			; True if previous click is highlighted

; Handles for pieces' device contexts
hPieceDC DWORD NUM_IMGS DUP(0)

; Brush handles
hWhiteBr		DWORD	?
hBlackBr		DWORD	?
hHLBr			DWORD	?
hCheckHLBr		DWORD	?
hCheckMateHLBr	DWORD	?

.code
; Implementation of WndProc for message processing
; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nc-winuser-wndproc
OldWndProc PROC, hWnd:DWORD, wpUMsg:DWORD, wpWParam:DWORD, wpLParam:DWORD
	; Get WP code
	MOV eax, wpUMsg

	CMP eax, WM_LBUTTONDOWN
	JZ wpClick

	; Jump to code action
	CMP eax, WM_PAINT
	JZ wpPaint
	CMP eax, WM_SQR
	JZ wpSqr
	CMP eax, WM_DESTROY
	JZ wpDestroy
	JMP wpSys

	wpClick:
		MOV eax, wpLParam
		CALL transCoordsToBoard
 		MOV curHL.coord, eax
		CALL LclickHandler
		JMP wpDone

	wpPaint:
		INVOKE BeginPaint,		hWnd,\			; hWnd
								ADDR paintParam	; lpPaint
		
		; Check if BeginPaint returned hdc
		CMP eax, NULL
		JNZ beganPaint
		
		; BeginPaint failed
		MOV eax, ERR_BEGINPAINT
		PUSH eax

		beganPaint:
		INVOKE EndPaint,		hWnd,\				; hWnd
								ADDR paintParam		; lpPaint
		JMP wpDone

	wpSqr:
		; 
		; Get MOVESTRUCT address from wParam
		MOV esi, wpWParam

		; Get square color
		XOR eax, eax
		MOV al, (MOVESTRUCT PTR [esi]).sqrColor

		CMP al, WHITE
		JZ isWhiteSqr

		CMP al, BLACK
		JZ isBlackSqr

		CMP al, HL
		JZ isHLSqr

		CMP al, CHECKHL
		JZ isCheckHLSqr

		CMP al, CHECKMATEHL
		JZ isCheckMateHLSqr

		isWhiteSqr:
			MOV eax, hWhiteBr
			JMP gotSqrColor

		isBlackSqr:
			MOV eax, hBlackBr
			JMP gotSqrColor

		isHLSqr:
			MOV eax, hHLBr
			JMP gotSqrColor

		isCheckHLSqr:
			MOV eax, hCheckHLBr
			JMP gotSqrColor

		isCheckMateHLSqr:
			MOV eax, hCheckMateHLBr
			JMP gotSqrColor

		gotSqrColor:
		; Save brush handle
		PUSH eax

		; Get RECT of square
		MOV eax, (MOVESTRUCT PTR [esi]).coord
		CALL transCoordsToWnd
		MOV edi, eax

		; Get handle to DC
		INVOKE GetDC,			hWndMain			; hWnd
		MOV hdc, eax

		; Return brush handle to eax
		POP eax
		INVOKE FillRect,		hdc,\				; hDC
								ADDR updateRect,\				; lprc
								eax					; hbr

		XOR eax, eax
		MOV al, (MOVESTRUCT PTR [esi]).piece
		CMP eax, NULL
		JZ wpDone
		CALL getImgOffset

		MOV esi, eax
		DEC esi
		INVOKE TransparentBlt,	hdc,\							; hdcDest
								updateRect.left,\				; xoriginDest
								updateRect.top,\	 			; yoriginDest
								sqrLen,\						; wDest
								sqrLen,\						; hDest
								hPieceDC[esi * TYPE DWORD],\	; hdcSrc
								0,\								; xoriginSrc
								0,\								; yoriginSrc
								sqrLen,\						; wSrc
								sqrLen,\						; hSrc
								COLOR_TRANS						; crTransparent

		JMP wpDone

	wpDestroy:
		INVOKE ExitProcess,		NULL
		JMP wpDone

	wpSys:

	wpDone:
	RET
OldWndProc ENDP

; @ Desc:		Handles left click event
LClickHandler PROC
; @ Params:		DWORD:	eax		-	a point
; @ Retunr:		VOID
	LOCAL clickMsg:WNDMSG, curSqrTL:DWORD
	MOV clickMsg.pt, eax
	CALL GetTopLeft
	MOV curSqrTL, eax
	CMP prevClick, eax
	JNZ checkMove
		LEA eax, clickMsg
		CALL ToggleHighlight
		JMP clickDone

	checkMove:
		MOV wndPass.uMsg, BP_MOVE
		MOV wndPass.pt, eax
		PUSH OFFSET wndPass
		CALL BoardAdapter		; Gets piece for move
		LEA eax, clickMsg
		PUSH eax
		MOV clickMsg.br, MV_ON
		CALL UpdateSquare
		MOV eax, prevClick
		MOV clickMsg.pt, eax
		MOV clickMsg.br, MV_OFF
		POP eax
		CALL UpdateSquare
		OR isPrevHL, TRUE
		JMP clickDone

	paintSqr:

	clickDone:
	MOV eax, curSqrTL
	MOV prevClick, eax
	RET
LClickHandler ENDP

; @	Desc:		Gets the brush handle for the specified color
GetBrushHandle PROC
; @ Params:		BYTE:	al	-	color code
; @ Return:		DWORD:	eax	-	handle to the brush
	CMP al, WHITE
	JZ whiteBr
	CMP al, BLACK
	JZ blackBr
	CMP al, CLICKHL
	JZ clickHLBr
	CMP al, CHECKHL
	JZ checkHLBr
	CMP al, CHECKMATEHL
	JZ checkMateHLBr
	
	whiteBr:
		MOV eax, hWhiteBr
		JMP done
	blackBr:
		MOV eax, hBlackBr
		JMP done
	clickHLBr:
		MOV eax, hHLBr
		JMP done
	checkHLBr:
		MOV eax, hCheckHLBr
		JMP done
	checkMateHLBr:
		MOV eax, hCheckMateHLBr
		JMP done

	done:
	RET
GetBrushHandle ENDP

; @ Desc:		Gets the device context of the bitmap at the provided offset
GetImgDC PROC
; @ Params:		BYTE:	al	-	image code
; @ Return:		DWORD:	eax	-	device context of a bitmap image
	PUSH edx
	PUSH ebx

	AND eax, 0FFh
	MOV eax, hPieceDC[eax * TYPE DWORD]

	POP ebx
	POP edx
	RET
GetImgDC ENDP

; @ Desc:		Produces a rect for a square specified by the bottom left corner of a point
GetSquareRect PROC
; @ Params:		DWORD:	eax			-	a point
;				DWORD:	[esp + 8]	-	a pointer to a RECT structure
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp
	PUSH esi
	MOV esi, [ebp + 8]

	PUSH eax							; Save point
	AND eax, 0FFFFh						; Get x coord
	MOV (RECT PTR [esi]).left, eax		; Set left bound
	ADD ax, SQR_LEN						; Set right bound
	MOV (RECT PTR [esi]).right, eax		;

	POP eax								; Restore point
	SHR eax, 16							; Shift y coord into ax
	MOV (RECT PTR [esi]).bottom, eax	; Set bottom bound
	SUB ax, SQR_LEN						; Set top bound
	MOV (RECT PTR [esi]).top, eax		;

	POP esi
	POP ebp
	RET 4
GetSquareRect ENDP

; @ Desc:		Gets the top left corner of the square containing a point
GetTopLeft PROC
; @ Params:		DWORD:	eax			-	a point
; @ Return:		DOWRD:	eax			-	top left corner of a square as a point
	PUSHM < edx, ebx, eax >

	; Get y coord
	SHR eax, 16
	PUSH eax
	MOV ebx, SQRLEN
	XOR edx, edx
	DIV bx
	POP eax
	SUB ax, dx
	POP edx
	SHL eax, 16

	; Get x coord
	MOV ax, dx
	PUSH eax
	XOR edx, edx
	DIV bx
	POP eax
	SUB ax, dx

	POPM < ebx, edx >
	RET
GetTopLeft ENDP

; @ Desc:		Paints a square the desired color
PaintSquare PROC
; @ Params:		DWORD:	eax			-	ptr to a WNDMSG struct
; @ Params:		DWORD:	[esp + 8]	-	hDC
; @ Return:		DWORD:	eax			-	ptr to a WNDMSG struct
	PUSH ebp
	MOV ebp, esp
	PUSH esi
	MOV esi, eax

	MOV eax, OFFSET updateRect
	MOV paint.pt, eax				; Set paint.pt to the RECT to be painted
	PUSH eax
	MOV eax, (WNDMSG PTR [esi]).pt
	CALL GetSquareRect				; Set updateRect to the square to be painted

	MOV eax, (WNDMSG PTR [esi]).img
	CALL GetImgDC
	MOV paint.img, eax

	MOV eax, (WNDMSG PTR [esi]).br
	CALL GetBrushHandle
	MOV paint.br, eax

	MOV eax, [ebp + 8]
	INVOKE FillRect,	eax,				; hDC
						ADDR updateRect,	; lprc
						paint.br			; hbr

	MOV eax, OFFSET paint
	POP esi 
	POP ebp
	RET 4
PaintSquare ENDP

; @ Desc:		Prints a piece or does nothing if piece is NULL
PaintPiece PROC
; @ Params:		DWORD:	eax			-	ptr to a WNDMSG struct
; @ Params:		DWORD:	[esp + 8]	-	hDC
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp
	PUSH esi
	MOV esi, eax

	CMP (WNDMSG PTR [esi]).img, NULL
	JZ done
	
	MOV eax, [ebp + 8]
	INVOKE TransparentBlt,	eax,							; hdcDest
							updateRect.left,				; xoriginDest
							updateRect.top,	 				; yoriginDest
							SQR_LEN,\						; wDest
							SQR_LEN,\						; hDest
							(WNDMSG PTR [esi]).img,			; hdcSrc
							NULL,							; xoriginSrc
							NULL,							; yoriginSrc
							SQR_LEN,						; wSrc
							SQR_LEN,						; hSrc
							COLOR_TRANS
	done:
	POP esi
	POP ebp
	RET 4
PaintPiece ENDP

; @ Desc:		Toggles highlight for the currect square
ToggleHighlight PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		VOID
	LOCAL HLMsg:WNDMSG, ptrHLMsg:DWORD
	copyLocal SIZEOF WNDMSG, eax, HLMsg
	MOV ptrHLMsg, eax

	TEST isPrevHL, TRUE
	JNZ toggleHL
		MOV HLMsg.br, MV_ON
		JMP updateSqr
	toggleHL:
		MOV HLMsg.br, MV_OFF
		JMP updateSqr
	updateSqr:
		XOR isPrevHL, TRUE
		MOV eax, ptrHLMsg
		CALL UpdateSquare

	RET
ToggleHighlight ENDP

; @ Desc:		Updates a square with the new color/image
UpdateSquare PROC
; @ Params:		DWORD:	eax		-	ptr to a WNDMSG
; @ Return:		VOID
	LOCAL updateMsg:WNDMSG
	PUSH edi
	PUSH esi
	MOV esi, eax
	LEA edi, updateMsg
	copyStruct SIZEOF WNDMSG, esi, edi

	MOV updateMsg.uMsg, BP_UPDATESQR
	copyStruct SIZEOF WNDMSG, edi, OFFSET wndPass
	MOV al, ADAPT_WNDMSG
	CALL BoardAdapter

	POP esi
	POP edi
	RET
UpdateSquare ENDP

;
transCoordsToWnd PROC
;	@ Params:	ax - x coordinate
;				eax upper half - y coordinate
;	@ Return:	eax - address of RECT
	PUSH esi		; Save esi

	; Get offset of RECT
	; Conserves coords in ecx
	MOV ecx, eax
	AND eax, 0FFFFh		; Get x coordinate
	DEC eax
	MOV ebx, 8
	MUL ebx
	MOVZX ebx, cx
	ADD eax, ebx
	DEC eax
	MOV ebx, SIZEOF RECT
	MUL ebx
	MOV esi, OFFSET updateRect
	ADD esi, eax

	; Get right and left sides of the square
	MOVZX eax, cx
	MOV ebx, sqrLen
	MUL ebx
	MOV updateRect.right, eax
	SUB eax, sqrLen
	MOV updateRect.left, eax

	; Flip y coordinate to align with window coord layout
	MOV eax, ecx
	SHR eax, 16
	NEG eax
	ADD eax, 8
	MOV ebx, sqrLen
	MUL ebx
	MOV updateRect.top, eax
	ADD eax, sqrLen
	MOV updateRect.bottom, eax

	; Return address of RECT
	MOV eax, esi
	POP esi			; Restore esi
	RET
transCoordsToWnd ENDP

;
transCoordsToBoard PROC
;	@ Params:	ax - x coordinate Wnd
;				eax upper half - y coordinate Wnd
;	@ Return:	ax - x coordinate board
;				eax upper half - y coordinate board
	; Save Wnd x coordinate in ecx
	MOVZX ecx, ax

	; Get board y coordinate
	SHR eax, 16
	MOV ebx, sqrLen
	XOR edx, edx
	DIV ebx
	NEG eax
	ADD eax, 8
	SHL eax, 16

	; Swap eax and ecx for division
	PUSH eax
	PUSH ecx
	POP eax
	POP ecx

	; Get board x coordinate
	XOR edx, edx
	MOV ebx, sqrLen
	DIV ebx
	INC eax

	; Pack x and y into eax
	ADD eax, ecx
	RET
transCoordsToBoard ENDP

;
GetImgOffset PROC
;	@ Params:	al - ASCII code for piece
;	@ Return:	eax - offset code for arrays with image info
	CMP al, 'Z'
	JG blackPiece 
	CMP al, WPAWN
	JZ offsetWPawn
	CMP al, WROOK
	JZ offsetWRook
	CMP al, WKNIGHT
	JZ offsetWKnight
	CMP al, WBISHOP
	JZ offsetWBishop
	CMP al, WQUEEN
	JZ offsetWQueen
	CMP al, WKING
	JZ offsetWKing

	offsetWPawn:
		MOV al, IMG_WP
		JMP gotOffset
	offsetWRook:
		MOV al, IMG_WR
		JMP gotOffset
	offsetWKnight:
		MOV al, IMG_WN
		JMP gotOffset
	offsetWBishop:
		MOV al, IMG_WB
		JMP gotOffset
	offsetWQueen:
		MOV al, IMG_WQ
		JMP gotOffset
	offsetWKing:
		MOV al, IMG_WK
		JMP gotOffset

	blackPiece:
		CMP al, BPAWN
		JZ offsetBPawn
		CMP al, BROOK
		JZ offsetBRook
		CMP al, BKNIGHT
		JZ offsetBKnight
		CMP al, BBISHOP
		JZ offsetBBishop
		CMP al, BQUEEN
		JZ offsetBQueen
		CMP al, BKING
		JZ offsetBKing

	offsetBPawn:
		MOV al, IMG_BP
		JMP gotOffset
	offsetBRook:
		MOV al, IMG_BR
		JMP gotOffset
	offsetBKnight:
		MOV al, IMG_BN
		JMP gotOffset
	offsetBBishop:
		MOV al, IMG_BB
		JMP gotOffset
	offsetBQueen:
		MOV al, IMG_BQ
		JMP gotOffset
	offsetBKing:
		MOV al, IMG_BK

	gotOffset:
	RET
GetImgOffset ENDP

END