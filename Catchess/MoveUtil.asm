INCLUDE Config.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE MoveStructs.inc

PUBLIC MoveCheck

.code

; @ Desc:		Calls the move checking procedure for a piece
MoveCheck PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG struct
; @ Return:		BYTE:	al		-	TRUE if move is valid, else FALSE
	LOCAL mvCheck:MOVEMSG, ptrMvCheck:DWORD
	copyLocal SIZEOF MOVEMSG, eax, mvCheck
	MOV ptrMvCheck, eax
	
	MOV al, mvCheck.prevPc
	charToLower al
	CMP al, 'p'
	JZ pawnMove

	pawnMove:
		JMP done

	done:
	RET
MoveCheck ENDP
END