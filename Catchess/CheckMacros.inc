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
testCheck MACRO moves, numMoves, kPc, jmpIfCheck, GetSqrContProc
; @ Param:		WORD:					moves			-	an array of board coords to test for check
;				BYTE | WORD | DWORD:	numMoves		-	number of moves to check
;				BYTE:					kPc				-	the king to test for check
;				LABEL:					jmpIfCheck		-	label to jump to if check
;				PROC:					GetSqrContProc	-	procedure to call to get square content
; @ Result:		BYTE:					al				-	BOOL: TRUE if check, else FALSE
	LOCAL isCheck, isNotCheck, done
	PUSHM < ebx, bc >
	MOV bl, piece		; Save piece
	POP ax				; Save bc
	CALL GetSqrContProc
	CMP al, bl
	JNZ isNotCheck
		MOV al, TRUE
		JMP done
	isNotCheck:
		MOV al, FALSE

done:
POPM < ebx, edx >
ENDM