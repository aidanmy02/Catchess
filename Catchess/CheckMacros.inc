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