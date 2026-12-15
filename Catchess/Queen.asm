INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE	AdapterDef.inc
INCLUDE CheckMacros.inc
INCLUDE CheckStructs.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC QueenCheck
PUBLIC QueenMove

EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN BishopCheck:PROTO
EXTERN RookCheck:PROTO
EXTERN BishopMove:PROTO
EXTERN RookMove:PROTO

EXTERN checkPass:CHECKMSG
EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG

.code
; @ Desc:		Determines if a queen move is valid
QueenMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL queenMv:MOVEMSG, ptrQueenMv:DWORD, qMvDiff:BOARDCOORD
	copyStruct MOVEMSG, [eax], queenMv
	MOV ptrQueenMv, eax

	MOV al, WROOK
	getSameColorPiece queenMv.prevPc, al
	MOV queenMv.prevPc, al	; Call RookMove through MoveProc
	MOV eax, ptrQueenMv		;
	CALL RookMove			;
	TEST al, TRUE			; If rook move valid, the queen move valid
	JNZ valid				;

	MOV al, WBISHOP
	getSameColorPiece queenMv.prevPc, al
	MOV queenMv.prevPc, al	; Call BishopMove through MoveProc
	MOV eax, ptrQueenMv		;
	PUSH ptrMMsg
	CALL BishopMove			;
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

; @ Desc:		Checks if a queen move resulted in check from the moving queen
QueenCheck PROC
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG
; @ Return:		BYTE:	al		-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD
	copyStruct CHECKMSG, [eax], cMsg
	MOV ptrCMsg, eax

	MOV al, WROOK
	getSameColorPiece cMsg.pc, al
	MOV cMsg.pc, al			; Call RookMove through MoveProc
	MOV eax, ptrCMsg		;
	CALL RookCheck			;
	TEST al, TRUE			; If rook move valid, the queen move valid
	JNZ done				;

	MOV al, WBISHOP
	getSameColorPiece cMsg.pc, al
	MOV cMsg.pc, al			; Call BishopMove through MoveProc
	PUSH ptrCMsg			;
	CALL BishopCheck		;
	TEST al, TRUE			; If bishop move valid, the queen move valid

	done:
	RET
QueenCheck ENDP
END