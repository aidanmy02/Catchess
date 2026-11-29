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
; @ Result:		cMsg pc is op color king and curCoord is the king's position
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
	POP esi
ENDM