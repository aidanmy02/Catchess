INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE BoardDef.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC KnightMove
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG
.code
; @ Desc:		Determines if a rook move is valid
KnightMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL knightMv:MOVEMSG, ptrKnightMv:DWORD, nMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, knightMv
	MOV ptrKnightMv, eax

	PUSHM < edx, ecx, ebx >

	valid:
		MOV al, TRUE
		JMP done

	invalid:
		MOV al, FALSE
		JMP done
	
	done:
	POPM < ebx, ecx, edx >
	RET
KnightMove ENDP
END