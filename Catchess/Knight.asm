INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE CheckMacros.inc
INCLUDE AdapterDef.inc
INCLUDE CheckStructs.inc
INCLUDE BoardDef.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC KnightCheck
PUBLIC KnightMove

EXTERN CheckAdapter:PROTO
EXTERN GetSquareContentCheck:PROTO
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN checkPass:CHECKMSG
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
		isValidDest knightMv.curCoord, <>,\
					knightMv.prevPc, knightMv.curPc,\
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

; Desc:		Checks if a knight move resulted in check
KnightCheck PROC
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG
; @ Return:		BYTE:	al		-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, kPos:BOARDCOORD, kPc:BYTE, nPc:BYTE
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	MOV kPc, WKING					; Get the opposite color king
	getOpColorPiece cMsg.pc, kPc	;

	getKnightMoves cMsg.curCoord, nMoves
	PUSHM < ebx, eax >
	testCheckNoBlock nMoves, al, kPc, GetSquareContentCheck

	MOV ebx, eax			; Save result before deallocMoves
	POP eax					; deallocate pMoves from stack
	deallocMoves al, ah		;
	MOV eax, ebx			; Restore result
	POP ebx					; Restore ecx
	RET
KnightCheck ENDP
END