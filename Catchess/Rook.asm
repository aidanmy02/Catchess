INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE MoveDef.inc
INCLUDE MoveMacros.inc
INCLUDE MoveStructs.inc

PUBLIC RookMove
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG

.code
; @ Desc:		Determines if a rook move is valid
RookMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL rookMv:MOVEMSG, ptrRookMv:DWORD, rMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, rookMv
	MOV ptrRookMv, eax

	mathDiff rookMv.curCoord.x, rookMv.prevCoord.x
	MOV rMvDiff.x, al
	mathDiff rookMv.curCoord.y, rookMv.prevCoord.y
	MOV rMvDiff.y, al

	getRInc rMvDiff
	CMP rMvDiff, NULL
	JZ invalid

	startRookLoop:
		LOOP rookLoop
		JMP valid
		rookLoop:

	JMP startRookLoop
		

	valid:
		MOV al, TRUE
		JMP done

	invalid:
		MOV al, FALSE
		JMP done

	done:
	RET
RookMove ENDP

END