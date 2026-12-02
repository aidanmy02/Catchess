; @ Desc:		Gets the opposite colored king of a piece
getOpColorKing MACRO piece
; @ Params:		BYTE:	pc	-	a piece code
; @ Result:		BYTE:	pc	-	piece code of the opposite color king
	LOCAL blackPc, done
	jmpIfBlack piece, blackPc
		MOV piece, BKING
		JMP done
	blackPc:
		MOV piece, WKING
done:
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

; @ Desc:		Gets the opposite colored king's coord
getOpColorKingCoord MACRO piece, ptrCMsg
; @ Params:		BYTE:	pc			-	a piece code
;				PTR:	ptrCMsg		-	ptr to a CHECKMSG
; @ Result:		pc contains op color king and ax contains king coord
; @ Comments:	Overwrites eax
	PUSHM < esi, ptrCMsg >
	MOV al, piece
	POP esi

	copyStruct SIZEOF CHECKMSG, esi, OFFSET checkPass
	MOV checkPass.uMsg, CP_KINGPOS
	MOV ah, WKING
	getOpColorPiece al, ah
	MOV piece, ah
	MOV checkPass.pc, ah
	MOV al, ADAPT_CHECKMSG
	CALL CheckAdapter
	MOV ax, checkPass.curCoord
	POP esi
ENDM

; @ Desc:		Tests if a square contains the input pieces
testCheckNoBlock MACRO moves, numMoves, kPc, GetSqrContProc
; @ Param:		LABEL:					moves			-	label for an array of board coords to test for check
;				BYTE | WORD | DWORD:	numMoves		-	number of moves to check
;				BYTE:					kPc				-	the king to test for check
;				LABEL:					jmpIfCheck		-	label to jump to if check
;				PROC:					GetSqrContProc	-	procedure to call to get square content
; @ Result:		BYTE:					al				-	BOOL: TRUE if check, else FALSE
	LOCAL testCheckLoop, isCheck, isNotCheck, done
	PUSHM < ecx, ebx >
	IFIDNI <numMoves>, <bl>
		PUSH bx
		MOV bl, kPc
		POP cx
		AND ecx, 0FFh
	ELSE
		MOV bl, kPc			; Save piece
		MOVM ecx, numMoves
		DEC ecx
	ENDIF

	CMP ecx, NULL	; No moves to check case
	JZ isNotCheck	;

	testCheckLoop:
	MOV ax, moves[ecx * TYPE BOARDCOORD]
	CALL GetSqrContProc
	CMP al, bl
	JZ isCheck
	DEC ecx
	CMP ecx, NULL
	JNL testCheckLoop
	JMP isNotCheck

	isCheck:
		MOV al, TRUE
		JMP done
	isNotCheck:
		MOV al, FALSE

done:
POPM < ebx, ecx >
ENDM

; @ Desc:		Tests if a square contains the input pieces
testCheckWithBlock MACRO moves, numMoves, kPc, GetSqrContProc
; @ Param:		LABEL:					moves			-	label for an array of board coords to test for check
;				BYTE | WORD | DWORD:	numMoves		-	number of moves to check
;				BYTE:					kPc				-	the king to test for check
;				LABEL:					jmpIfCheck		-	label to jump to if check
;				PROC:					GetSqrContProc	-	procedure to call to get square content
; @ Result:		BYTE:					al				-	BOOL: TRUE if check, else FALSE
; @ Comments:	The array of values must be in order the should be checked for a blocking piece
	LOCAL testCheckLoop, isCheck, isNotCheck, done
	PUSHM < ecx, ebx >
	CMP numMoves, NULL	; No moves to check case
	JZ isNotCheck		;
	IFIDNI <numMoves>, <bl>
		PUSH bx
		MOV bl, kPc
		POP cx
		AND ecx, 0FFh
	ELSE
		MOV bl, kPc			; Save piece
		MOVM ecx, numMoves
		DEC ecx
	ENDIF

	testCheckLoop:
	MOV ax, moves[ecx * TYPE BOARDCOORD]
	CALL GetSqrContProc
	CMP al, bl
	JZ isCheck
	CMP al, NULL
	JNZ isNotCheck
	DEC ecx
	CMP ecx, NULL
	JNL testCheckLoop
	JMP isNotCheck

	isCheck:
		MOV al, TRUE
		JMP done
	isNotCheck:
		MOV al, FALSE

done:
POPM < ebx, ecx >
ENDM