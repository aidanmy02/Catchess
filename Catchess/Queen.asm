INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE BoardDef.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC QueenMove

EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN BishopMove:PROTO
EXTERN RookMove:PROTO

EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG

.code
; @ Desc:		Determines if a queen move is valid
QueenMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL queenMv:MOVEMSG, ptrQueenMv:DWORD, qMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, queenMv
	MOV ptrQueenMv, eax

	MOV queenMv.prevPc, 'r'	; Call RookMove through MoveProc
	MOV eax, ptrQueenMv		;
	CALL MoveProc			;
	TEST al, TRUE			; If rook move valid, the queen move valid
	JNZ valid				;

	MOV queenMv.prevPc, 'b'	; Call BishopMove through MoveProc
	MOV eax, ptrQueenMv		;
	CALL MoveProc			;
	TEST al, TRUE			; If bishop move valid, the queen move valid
	JNZ valid				;
	JMP invalid				; If neither rook nor bishop moves are valid, invalid move

	valid:
		MOV al, TRUE
		JMP done

	invalid:
		MOV al, FALSE
		JMP done

	done:
	RET
QueenMove ENDP
END