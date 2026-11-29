; @ Desc:		Gets the opposite colored king of a piece
getOpColorKing MACRO pc
; @ Params:		BYTE:	pc	-	a piece code
; @ Result:		BYTE:	pc	-	piece code of the opposite color king
	LOCAL blackPc, done
	jmpIfBlack pc, blackPc
		MOV pc, BKING
		JMP done
	blackPc:
		MOV pc, WKING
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
	getOpColorKing al
	MOV piece, al
	MOV checkPass.pc, al
	MOV al, ADAPT_CHECKMSG
	CALL CheckAdapter
	MOV ax, checkPass.curCoord
	POP esi
ENDM
testCheck MACRO bc, piece
	LOCAL isCheck, isNotCheck, done
	PUSH < edx, ebx, bc >
	MOV bl, piece		; Save piece
	POP dx				; Save bc
	MOV ax, dx
	isValidCoord ax
	TEST al, TRUE
	JZ isNotCheck
	MOV ax, dx
	CALL GetSquareContentCheck
	CMP al, bl
	JNZ isNotCheck
		MOV al, TRUE
		JMP done
	isNotCheck:
		MOV al, FALSE
done:
POPM < ebx, edx >
ENDM