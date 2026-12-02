; @ Desc:		Allocates local variable on stack for a getMoves macro
allocMoves MACRO numMoves:REQ, name:REQ, regs
; @ Params:		BYTE | WORD | DWORD:	numMoves	-	the number of moves that was passed back by getMoves
; @ Result:		Local variable deallocated
; @ Comments:	esi and eax are overwritten
;				esi cannot be one for the regs values
	MOVM eax, numMoves
	PUSH eax
	SHL eax, 1					; Multiply by two since moves are WORDs
	ADD eax, TYPE DWORD			; For eax pushed on stack
	ADD esp, eax				; Go to where pushad push occured
	XOR esi, esi				; esi to hold size of all regs added up
	FOR reg, <regs>
		POP reg
		ADD esi, TYPE reg		; To ensure stack returns to correct position
	ENDM
	ADD eax, esi
	SUB esp, eax
	MOV eax, esi				; Move size of regs into eax, always less than a byte
	SHL ax, 8					; Save reg sizes in ah
	POP esi						; Restore numMoves, always less than a byte (max 63)
	ADD eax, esi				; Save numMoves in al
	MOV esi, esp
	name EQU WORD PTR [esi]
ENDM

; @ Desc:		Deallocates local variable on stack after a getMoves macro
deallocMoves MACRO numMoves, regBytes
; @ Params:		BYTE:	numMoves	-	the number of moves that was passed back by getMoves
; @ Result:		Local variable deallocated
; @ Comments:	Overwrites eax
	IFIDNI <regBytes>,<al>
		PUSH ebx			; If regBytes in al, save and then move vals
		PUSH ax				;
		MOV al, numMoves	;
		POP bx				;
		MOV ah, bl			;
		POP ebx				;
	ENDIF
	MOV al, numMoves
	MOV ah, regBytes
	SHL al, 1	; Multiply by two since moves are WORDs
	ADD al, ah
	AND eax, 0FFh
	ADD esp, eax
ENDM

; @ Desc:		Jumps to the label specified by the parameter if a piece is black
jmpIfBlack MACRO pc, lbl
; @ Params:		BYTE | WORD | DWORD:	pc	-	a register or memory location containing a piece code
; @ Result:	Jumps to label if piece is black
	CMP pc, 'a'
	JNB lbl
ENDM

; @ Desc:		Determines if two pieces are different colors
isDiffColor MACRO pc1, pc2
; @ Params:		BYTE:	pc1		-	piece code
;				BYTE:	pc1		-	piece code
; @ Result:		BYTE:	al		-	TRUE if different colors, else FALSE
; @ Comments:	If pc1 or pc2 is NULL, considered diff colors
	LOCAL same, diff, blackpc1, done
	IFIDNI <pc2>, <al>
		PUSH ebx
		PUSH eax
		MOV al, pc1
		POP ebx
		MOV ah, bl
		POP ebx
	ELSE
		MOV al, pc1
		MOV ah, pc2
	ENDIF

	jmpIfBlack pc1, blackPc1
		CMP ah, 'a'		; If pc1 not black and pc2 black, then diff
		JNB diff		;
		CMP al, NULL	; If pc1 not black and pc1 NULL, then diff
		JZ diff			;
		CMP ah, NULL	; If pc1 not black and pc2 NULL, then diff
		JZ diff			;
		JMP same
	blackPc1:
		CMP ah, 'Z'		; If pc1 black and pc2 not black, then diff
		JNA diff		;
		JMP same

	same:
		MOV al, FALSE
		JMP done
	diff:
		MOV al, TRUE
		JMP done
done:
ENDM

; @ Desc:		Gets the correct increment based on the rook movement and diff coord
getBInc MACRO dCoord
; @ Params:		WORD:	dCoord		-	diff between destination and source square
; @ Result:		WORD:	dCoord		-	correct increment or FALSE if not valid
;				WORD:	al			-	abs x diff
; @ Comments:	eax and dCoord are overwritten
	LOCAL setInc, setFW, setFWP, setBWP, invalid, done
	PUSHM < dCoord, dCoord >	; one push for move, one for save
	POP ax

	mathAbs al			; If diff of absolute values of x and y not the same, then invalid
	mathAbs ah			;
	CMP al, NULL		; If (al and ah not equal) or (al or ah) NULL, invalid
	JZ invalid			;
		CMP al, ah		;
		JZ setInc		;
	invalid:
		POP ax				; Pop dCoord to realign stack
		MOV dCoord, FALSE		; Invalid move
		JMP done

	setInc:
		POP ax			; If x change is positive, set a forward increment
		CMP al, NULL	;
		JNL setFW		;
			CMP ah, NULL
			JNG setBWP
				MOV dCoord, BNEG
				JMP done
			setBWP:
				MOV dCoord, BPOS
				JMP done
		setFW:
			CMP ah, NULL
			JNL setFWP
				MOV dCoord, FNEG
				JMP done
			setFWP:
				MOV dCoord, FPOS
				JMP done

done:
	mathAbs al		; Set al to abs diff
ENDM

; @ Desc:		Gets the correct increment based on the rook movement and diff coord
getRInc MACRO dCoord
; @ Params:		WORD:	dCoord		-	diff between destination and source square
; @ Result:		WORD:	dCoord		-	correct increment or FALSE if not valid
;				WORD:	al			-	abs diff of changing coord
; @ Comments:	eax and dCoord are overwritten
	LOCAL setV, setH, setVI, setHI, done
	PUSH dCoord
	POP ax

	CMP al, NULL
	JZ setV
	CMP ah, NULL
	JZ setH
	MOV dCoord, FALSE
	JMP done
		
	setV:
		MOV al, ah
		CMP al, NULL
		JG setVI
			MOV dCoord, VNEG
			JMP done
		setVI:
			MOV dCoord, VPOS
			JMP done
	setH:
		CMP al, NULL
		JG setHI
			MOV dCoord, HNEG
			JMP done
		setHI:
			MOV dCoord, HPOS
			JMP done

done:
ENDM

; @ Desc:		Gets bishop moves in the direction of the increment provided
getBishopMovesDirected MACRO bc:REQ, incr:REQ, name:REQ
; @ Params:		WORD:	bc			-	a board coord
;				WORD:	incr		-	increment for bishop moves
;				LABEL:	name		-	name for local variable
; @ Result:		name refers to a local variable and esi contains the ptr
	LOCAL bMoveLoop, done
	PUSHM < ecx, ebx, bc >
	MOV bx, incr
	POP ax
	XOR ecx, ecx

	bMoveLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, done	; If square is not valid, then done
	JMP bMoveLoop
done:
allocMoves ecx, name, < ebx, ecx >
ENDM

; @ Desc:		Gets bishop moves in all possible directions
getBishopMovesUndirected MACRO bc:REQ, name:REQ
; @ Params:		WORD:	bc			-	a board coord
;				LABEL:	name		-	name for local variable
; @ Result:		name refers to a local variable and esi contains the ptr
	LOCAL fwdPosLoop, fwdNegLoop, bwdPosLoop, bwdNegLoop,\
		  initFwdNegLoop, initBwdPosLoop, initBwdNegLoop, done
	PUSHM < edx, ecx, ebx, bc >
	POP dx
	MOV ax, dx
	MOV bx, FPOS
	XOR ecx, ecx

	fwdPosLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, initFwdNegLoop	; If square is not valid, then next inc
	JMP fwdPosLoop
	initFwdNegLoop:
		MOV ax, dx
		MOV bx, FNEG
	fwdNegLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, initBwdPosLoop	; If square is not valid, then next inc
	JMP fwdNegLoop
	initBwdPosLoop:
		MOV ax, dx
		MOV bx, BPOS
	bwdPosLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, initBwdNegLoop	; If square is not valid, then next inc
	JMP bwdPosLoop
	initBwdNegLoop:
		MOV ax, dx
		MOV bx, BNEG
	bwdNegLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, done	; If square is not valid, then done
	JMP bwdNegLoop

done:
allocMoves ecx, name, < ebx, ecx, edx >
ENDM

; @ Desc:		Returns a local variable with possible king moves
getKingMoves MACRO bc:REQ, name:REQ
; @ Params:		WORD:	bc			-	a board coord
;				LABEL:	name		-	name for local variable
; @ Result:		name refers to a local variable and esi contains the ptr
	PUSHM < ecx, bc >
	POP ax
	XOR ecx, ecx

	INC al						; Check square to right
	isValidSquareMv ax, ecx
	INC ah						; Check upper right square
	isValidSquareMv ax, ecx
	DEC	al						; Check square above
	isValidSquareMv ax, ecx
	DEC al						; Check upper left square
	isValidSquareMv ax, ecx
	DEC ah						; Check square to left
	isValidSquareMv ax, ecx
	DEC ah						; Check bottom left corner
	isValidSquareMv ax, ecx
	INC al						; Check square below
	isValidSquareMv ax, ecx
	INC al						; Check bottom right corner
	isValidSquareMv ax, ecx

	allocMoves ecx, name, <ecx>
ENDM

; @ Desc:		Allocates a local variable with possible valid pawn moves for capturing
getPawnMovesCapt MACRO bc:REQ, p:REQ, name:REQ
; @ Params:		WORD:	bc		-	a board coord
;				BYTE:	p		-	WPAWN or BPAWN
;				LABEL:	name	-	name for local variable
; @ Result:		esi contains ptr to local variable with name
;				eax contains the number of board coords at name
;				esi is overwritten
	LOCAL blackPawn, getMoves
	PUSHM < edx, ecx, bc >
	XOR ecx, ecx
	jmpIfBlack p, blackPawn
		POP dx
		ADD dh, 1
		JMP getMoves
	blackPawn:
		POP dx
		SUB dh, 1
	getMoves:
		DEC dl
		isValidSquareMv dx, cl
		ADD dl, 2
		isValidSquareMv dx, cl
	allocMoves cl, name, < ecx, edx >
ENDM

; @ Desc:		Allocates a local variable with possible valid non-capture pawn moves 
getPawnMovesNotCapt MACRO bc:REQ, p:REQ, name:REQ
; @ Params:		WORD:	bc		-	a board coord
;				BYTE:	p		-	WPAWN or BPAWN
;				LABEL:	name	-	name for local variable
; @ Result:		Does not include forward 2 if it is not 
;				eax contains the number of board coords at name
;				if there were valid squares, esi contains ptr to local variable with name
;				if no valid squares, esi is not allocated; still need to use deallocMoves
;				eax, esi is overwritten
	LOCAL blackPawn, getMoves, done
	PUSHM < edx, ecx, ebx, bc >
	MOV ecx, NULL		; counter for valid moves
	jmpIfBlack p, blackPawn
		POP dx
		MOV bl, 1
		MOV bh, FALSE	; Initialized to false for isFwd2
		CMP dh, 2		; If second rank, fwd2 valid
		JNZ getMoves
		MOV bh, TRUE
		JMP getMoves
	blackPawn:
		POP dx
		MOV bl, -1
		MOV bh, FALSE	; Initialized to false for isFwd2
		CMP dh, 7
		JNZ getMoves
		MOV bh, TRUE
	getMoves:
		ADD dh, bl
		MOV ax, dx
		isValidSquareMv ax, ecx, done
			; fwd2 does not require isValidSquare because the initial condition
			;	tested above ensures that the square is always on the board
			ADD dh, bl
			PUSH dx
			INC ecx
			JMP done
done:
allocMoves cl, name, < ebx, ecx, edx >
ENDM

; @ Desc:		Returns a local variable with possible knight moves
getKnightMoves MACRO bc, name
; @ Params:		WORD:	bc		-	a board coord
;				LABEL:	name	-	what to call the local variable
; @ Result:		name refers to a local variable and esi contains the ptr
; @ Comments:	esi is restored when dealloc knight moves is called,
;					so no need to save before calling
	PUSH ecx
	XOR ecx, ecx
	PUSH bc
	POP ax
	ADD ah, 2		; Check knight moves 2 ranks above
	DEC al			; Check left
	isValidSquareMv ax, ecx
	ADD al, 2		; Check right
	isValidSquareMv ax, ecx
	SUB ah, 4		; Check knight moves 2 ranks below
	isValidSquareMv ax, ecx
	SUB al, 2		; Check left
	isValidSquareMv ax, ecx
	ADD ah, 1		; Check knight moves 1 rank below
	DEC al			; Check left
	isValidSquareMv ax, ecx
	ADD al, 4		; Check right
	isValidSquareMv ax, ecx
	ADD ah, 2		; Check knight moves 1 rank above
	isValidSquareMv ax, ecx
	SUB al, 4		; Check left
	isValidSquareMv ax, ecx
	allocMoves ecx, nMoves, <ecx>
ENDM

; @ Desc:		Gets rook moves in the direction of the increment provided
getRookMovesDirected MACRO bc:REQ, incr:REQ, name:REQ
; @ Params:		WORD:	bc			-	a board coord
;				WORD:	incr		-	increment for rook moves
;				LABEL:	name		-	name for local variable
; @ Result:		name refers to a local variable and esi contains the ptr
	LOCAL rMoveLoop, done
	PUSHM < ecx, ebx, bc >
	MOV bx, incr
	POP ax
	XOR ecx, ecx

	rMoveLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, done	; If square is not valid, then done
	JMP rMoveLoop
done:
allocMoves ecx, name, < ebx, ecx >
ENDM

; @ Desc:		Gets rook moves in all possible directions
getRookMovesUndirected MACRO bc:REQ, name:REQ
; @ Params:		WORD:	bc			-	a board coord
;				LABEL:	name		-	name for local variable
; @ Result:		name refers to a local variable and esi contains the ptr
LOCAL hPosLoop, hNegLoop, vPosLoop, vNegLoop,\
		  initHPosLoop, initHNegLoop, initVPosLoop, initVNegLoop, done
	PUSHM < edx, ecx, ebx, bc >
	POP dx
	MOV ax, dx
	MOV bx, HPOS
	XOR ecx, ecx

	hPosLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, initHNegLoop	; If square is not valid, then next inc
	JMP hPosLoop
	initHNegLoop:
		MOV ax, dx
		MOV bx, HNEG
	hNegLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, initVPosLoop	; If square is not valid, then next inc
	JMP hNegLoop
	initVPosLoop:
		MOV ax, dx
		MOV bx, VPOS
	vPosLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, initVNegLoop	; If square is not valid, then next inc
	JMP vPosLoop
	initVNegLoop:
		MOV ax, dx
		MOV bx, VNEG
	vNegLoop:
		ADD al, bl
		ADD ah, bh
		isValidSquareMv ax, ecx, done	; If square is not valid, then done
	JMP vNegLoop

done:
allocMoves ecx, name, < ebx, ecx, edx >
ENDM

; @Desc:		Gets the opposite colored piece compared to the first argument
getOpColorPiece MACRO pc1, pc2
; @ Params:		BYTE:	pc	-	a piece code
; @ Result:		BYTE:	pc	-	piece code of the opposite color king
	LOCAL blackPc, done
	jmpIfBlack pc1, blackPc
		charToLower pc2
		JMP done
	blackPc:
		charToUpper pc2
done:
ENDM

; @Desc:		Gets the same colored piece compared to the first argument
getSameColorPiece MACRO pc1, pc2
; @ Params:		BYTE:	pc	-	a piece code
; @ Result:		BYTE:	pc	-	piece code of the same color
	LOCAL blackPc, done
	jmpIfBlack pc1, blackPc
		charToUpper pc2
		JMP done
	blackPc:
		charToLower pc2
done:
ENDM

; @ Desc:		Determines if a pc signifies an empty square (is NULL)
isEmptySqr MACRO pc:REQ
; @ Params:		BYTE:	pc			-	a piece code
; @ Result:		BYTE:	al			-	TRUE if pc is NULL, else FALSE
; @ Comments:	Overwrites al
	LOCAL notEmpty, done
	CMP pc, NULL
	JNZ notEmpty
		MOV al, TRUE
		JMP done
	notEmpty:
		MOV al, FALSE

done:
ENDM

; @ Desc:		Determines if a pc signifies an non-empty square (is not NULL)
isNotEmptySqr MACRO pc:REQ
; @ Params:		BYTE:	pc			-	a piece code
; @ Result:		BYTE:	al			-	FALSE if pc is NULL, else TRUE
; @ Comments:	Overwrites al
	isEmptySqr pc
	XOR al, TRUE
ENDM

; @ Desc:		Determines if a sqr is a valid based on coord and params
isValidDest MACRO bc:REQ, sqrCont, pc1, pc2, mCmp:REQ, lbl:REQ
; @ Params:		WORD:	bc			-	board coord
;				PROC:	sqrCont		-	a procedure to call to get square content
;				BYTE:	pc			-	piece code to compare to
;				MACRO:	mCmp		-	comparison macro for pieces
;				LABEL:	lbl			-	label to jump to if isValidSquare or mCmp returns false
; @ Result:		If invalid, jumps to label
; @ Comments:	eax cannot be an argument; overwrites eax
;				If pc2 is provided, mCmp takes only pc1 and pc2 as arguments
;				If no sqrCont procedure is provided, then mCmp takes pc1
;				If pc1 is not provided, then mCmp takes the resutl of sqrCont
;				If pc1 and sqrCont provided, then mCmp takes sqrCont result and pc1 as args
;				mCmp must return true or false
	LOCAL cleanStack, done
	PUSHM < bc, bc >	
	POP ax
	isValidSquare ax
	CMP ax, FALSE
	JZ cleanStack
		POP ax
		IFNB <pc2>			; If pc2 not blank, mCmp pc1 and pc2
			mCmp pc1, pc2	;
		ELSE
			IFB <sqrCont>	; If pc2 blank and no sqrCont procedure, mCmp pc1
				mCmp pc1	;
			ELSE
				CALL sqrCont
				IFB <pc1>
					mCmp al
				ELSE
					mCmp al, pc1
				ENDIF
			ENDIF
		ENDIF
		CMP al, TRUE
		JNZ lbl
		JMP done
	cleanStack:
		POP ax
		JMP lbl
done:
ENDM

; @ Desc:		Basically, is valid square, but for getMove macros just because it's repetitive
isValidSquareMv MACRO bc:REQ, ctr:REQ, jmpHereIfFalse
; @ Params:		WORD:	bc					-	a board coord
;				BYTE | WORD | DWORD: ctr	-	a counter variable for number of bcs pushed on stack
;				LABEL:	jmpIfFalse			-	label to jump to if FALSE
; @ Result:		Jumps to lable if isValidSquare returns false
;				If TRUE, pushes bc on stack
LOCAL valid, done
	PUSH bc
	isValidSquare bc
	TEST bc, TRUE
	IFB <jmpHereIfFalse>
		JNZ valid
	ELSE
		JNZ valid
		POP bc
		JMP jmpHereIfFalse
	ENDIF
	POP bc
	JMP done
	valid:
		INC ctr
		POP bc		; Restore bc value
		PUSH bc
done:
ENDM

; @ Desc:		Determines if a board coord is a valid square
isValidSquare MACRO bc
; @ Param:		WORD:	bc	-	board coord
; @ Result:		WORD:	bc	-	BOOL - TRUE if valid square, else false
	LOCAL invalid, done
	PUSH bc
	POP ax
	CMP al, NULL		; If x less than 1, invalid
	JNA invalid			;
	CMP al, NUM_COLS	; If x greater than num cols, then invalid
	JA invalid			;
	CMP ah, NULL		; If y less than 1, invalid
	JNA invalid			; 
	CMP ah, NUM_ROWS	; If y greater than num rows, then invalid
	JA invalid			;
		MOV bc, TRUE
		JMP done
	invalid:
		MOV bc, FALSE

done:
ENDM

; @ Desc:		Determines if a piece is black
isBlackPiece MACRO pc
; @ Params:		BYTE:	pc	-	piece code
; @ Result:		BYTE:	pc	-	BOOL - TRUE if pc is black, else FALSE
; @ Comments:	Assumes pc is a valid piece
	LOCAL wp, done
	CMP pc, 'a'
	JNG wp
		MOV pc, TRUE
		JMP done
	wp:
		MOV pc, FALSE
done:
ENDM