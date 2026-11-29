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
getOpColorKingCoord MACRO pc, ptrCMsg
; @ Params:		BYTE:	pc			-	a piece code
;				PTR:	ptrCMsg		-	ptr to a CHECKMSG
; @ Result:		cMsg pc is op color king and curCoord is the king's position
	PUSHM < esi, eax, ptrCMsg >
	MOV al, pc
	POP esi, ptrCMsg
	cMsg TEXTEQU <(CHECKMSG PTR [esi])>

	MOV cMsg.uMsg, CP_KINGPOS
	MOV al, cMsg.pc
	getOpColorKing al
	MOV cMsg.pc, al
	copyStruct SIZEOF CHECKMSG, cMsg, OFFSET checkPass
	MOV al, ADAPT_CHECKMSG
	CALL CheckAdapter

ENDM