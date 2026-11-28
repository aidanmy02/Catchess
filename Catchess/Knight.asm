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

	mathAbsDiff knightMv.curCoord.x, knightMv.prevCoord.x
	MOV nMvDiff.x, al
	mathAbsDiff knightMv.curCoord.y, knightMv.prevCoord.y
	MOV nMvDiff.y, al

	MOV ax, nMvDiff

	CMP al, 2		; If abs change in x is 2, check knight moves to an adjacent rank
	JZ adjRank		;
		CMP ah, 2	; If abs change in y is 2, check knight moves to an adjacent file
		JZ adjFile	;
		JMP invalid
	adjRank:
		CMP ah, 1	; If abs change x = 2 and y != 1, then invalid
		JNZ invalid	;
		JMP knightDest	; Abs change x = 2 and y = 1
	adjFile:
		CMP al, 1	; If abs change x != 1 and y = 2, then invalid
		JNZ invalid	;
		JMP knightDest	; Abs change x = 1 and y = 2

	knightDest:
		isValidDest knightMv.curCoord, <GetSquareContentMv>, knightMv.prevPc, knightMv.curPc,\
					<isDiffColor>, invalid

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