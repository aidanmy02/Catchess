; hMsg and hRet must be registers that can be used for base-index ops

; @ Description: Converts a point to a board coord
wndToBoardBc MACRO sqrLen, pt
; @ Params:		sqrLen	-	size of a square in the window
;				pt		-	a point with x and y as words
;
; @ Result:		ax:		board coord value
	PUSH ebx
	PUSH edx
	
	PUSH sqrLen	; Move with push/pop in case eax, ebx are params
	PUSH pt		;
	POP eax		;
	POP ebx		;
	
	XOR edx, edx; Get x coord of board coord
	DIV bx		;
	INC ax		;

	ROR eax, 16	; Move high word into ax
	XOR edx, edx; Get y coord of board coord
	DIV bx		;
	INC ax		;

	MOVZX ebx, ax	; Put coords in correct position
	ROR eax, 16		;
	MOV ah, bl		;

	POP edx
	POP ebx
ENDM

; @ Description: Converts an image code to a piece code
wndToBoardPc MACRO imgCode
; @ Params:		imgCode:	the code for the image of the piece
; @ Result:		al:			piece code
	PUSH esi
	PUSH ebp
	PUSH imgCode
	POP ebp
	MOV esi, OFFSET pcImgAdapt
	MOV al, [esi + ebp]
	POP ebp
	POP esi
ENDM

; @ Description: Converts a board coord to a point specifying the bottom left corner of the square
boardToWndPt MACRO sqrLen, x, y
; @ Params:		DWORD:	sqrLen	-	size of a square in the window
;				DWORD:	x		-	x coord of board coord
;				DWORD:	y		-	y coord of board coord
; @ Result:		DWORD:	eax		-	point value
	PUSHREG < edx, ebx, y, sqrLen, x, sqrLen >
	POP ebx
	POP eax

	MUL bx			; Get x coord of point
	POP ebx			; Get sqrLen
	POP edx			; Get y coord of board coord
	PUSH eax		; Save x coord of point
	
	MOV eax, edx
	MUL bx			; Get y coord of point
	ROR eax, 16		; Rotate y into correct position
	POP ebx			; Move x into correct position
	MOV ax, bx		;

	POP ebx
	POP edx
ENDM

; @ Description: Converts an image code to a piece code
boardToWndImg MACRO pcCode
; @ Params:		eax:	piece code
; @ Result:		al:		image code
	PUSH edi
	PUSH ecx

	MOV ecx, NUM_IMGS			; Scan for piece in array to get offset of imgs
	MOV edi, OFFSET pcImgAdapt	;
	MOV al, pcCode				;
	REPNE SCASB					;
	DEC edi						;
	SUB edi, OFFSET pcImgAdapt	;
	MOV eax, edi				;

	POP ecx
	POP edi
ENDM

; @ Desc:		Gets brush handle for move type
boardToWndBr MACRO mvCode, bc
; @ Params:		BYTE:	mvCode	-	code for move type
; @ Result:		DWORD:	eax		-	handle to brush object
	LOCAL done
	MOVZX eax, mvCode

	CMP al, MV_INVALID
	JZ getSqrColor
	CMP al, MV_VALID
	JZ getHL
	CMP al, MV_CHECK
	JZ getCheckHL
	CMP al, MV_CHECKMATE
	JZ getCheckMateHL

	getSqrColor:
		MOVZX eax, bc
		CALL GetSquareColor
		CMP al, WHITE
		JZ whiteBr
			MOV eax, hBlackBr
			JMP done
		whiteBr:
			MOV eax, hWhiteBr
			JMP done
	getHL:
		MOV eax, hHLBr
		JMP done
	getCheckHL:
		MOV eax, hCheckHLBr
		JMP done
	getCheckMateHL:
		MOV eax, hCheckMateHLBr
		JMP done

done:
ENDM

boardToMove MACRO hSrc, hDest
	
ENDM

moveToBoard MACRO hSrc, hDest
	
ENDM