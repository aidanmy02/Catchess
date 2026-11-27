INCLUDE Config.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE MoveStructs.inc

PUBLIC PawnMove
.code
; @ Desc:		Determines if a pawn move is valid
PawnMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
;				BYTE:	ah		-	true if forward 2 move and valid move, else false
	LOCAL pawnMv:MOVEMSG, ptrPawnMv:DWORD, pMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, pawnMv
	MOV ptrPawnMv, eax


	mathAbsDiff pawnMv.curCoord.x, pawnMv.prevCoord.x
	MOV pMvDiff.x, al
	mathAbsDiff pawnMv.curCoord.y, pawnMv.prevCoord.y
	MOV pMvDiff.y, al

	CMP pMvDiff.x, NULL		; If move goes outside of column of prev, check for capture
	JNZ capture				;

	capture:

	valid:
		MOV al, TRUE
		JMP done

	invalid:
		MOV al, FALSE 

	done:
	RET
PawnMove ENDP

END