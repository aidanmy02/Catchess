; @ Desc:		Sends a MSG to an adapter
adapt MACRO msg:REQ, adaptCode:REQ, adaptProc:REQ
; @ Params:		LABEL:	msg			-	name of a message to be sent
;				DWORD:	adaptCode	-	adapter code to be sent
;				PROC:	adaptProc	-	procedure to call
	LEA eax, msg
	PUSH eax
	MOV eax, adaptCode
	PUSH eax
	CALL <adaptProc>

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
	
	PUSH eax
	XOR edx, edx; Get x coord of board coord
	DIV bx		;
	INC al		;
	POP edx		; Get original point
	PUSH eax	; Save x coord of board coord

	MOV eax, edx
	SHR eax, 16	; Move high word into ax
	XOR edx, edx; Get y coord of board coord
	DIV bx		;
	NEG al		;
	ADD al, NUM_COLS

	MOV ah, al	; Move y board coord into ah
	POP edx		;
	MOV al, dl	; Move x board coord into al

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
	PUSHM < edx, ebx, y, x, sqrLen >
	POP ebx
	POP eax
	DEC eax
	MUL bx			; Get x coord of point

	POP edx			; Get y coord of board coord
	PUSH eax		; Save x coord of point
	MOV eax, edx	; Get flipped y coord
	DEC eax			;
	NEG eax			;
	ADD eax, NUM_ROWS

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

	CMP al, MV_OFF
	JZ getSqrColor
	CMP al, MV_ON
	JZ getHL
	CMP al, MV_CHECK
	JZ getCheckHL
	CMP al, MV_CHECKMATE
	JZ getCheckMateHL

	getSqrColor:
		MOVZX eax, bc
		CALL GetSquareColor
		AND eax, 0FFh
		JMP done
	getHL:
		MOV eax, CLICKHL
		JMP done
	getCheckHL:
		MOV eax, CHECKHL
		JMP done
	getCheckMateHL:
		MOV eax, CHECKMATEHL
		JMP done

done:
ENDM

boardToMoveIsWhiteMv MACRO hSrc, hDest
	
ENDM

moveToBoardPc MACRO hSrc, hDest
	
ENDM