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
	LOCAL pawnMv:MOVEMSG, ptrPawnMv:DWORD
	copyLocal SIZEOF MOVEMSG, eax, pawnMv
	MOV ptrPawnMv, eax


	exchange pawnMv.prevCoord, pawnMv.curCoord
	RET
PawnMove ENDP

END