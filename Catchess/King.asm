INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE BoardDef.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC KingMove
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO
EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG
.code
; @ Desc:		Determines if a king move is valid
KingMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL kingMv:MOVEMSG, ptrKingMv:DWORD, kMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, kingMv
	MOV ptrKingMv, eax

	PUSHM < edx, ecx, ebx >

	mathAbsDiff kingMv.curCoord.x, kingMv.prevCoord.x
	MOV kMvDiff.x, al
	mathAbsDiff kingMv.curCoord.y, kingMv.prevCoord.y
	MOV kMvDiff.y, al

	MOV ax, kMvDiff
	OR ax, 0101h		; Set bit 0 of x and y coords
	XOR ax, 0101h		; If any other bit than bit 0 is set, then invalid
	JNZ invalid			;

	isValidDest kingMv.curCoord, <>,\
				kingMv.prevPc, kingMv.curPc,\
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
KingMove ENDP
END