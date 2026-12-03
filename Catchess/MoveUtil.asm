INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
INCLUDE ChessMacros.inc
INCLUDE AdapterDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC GetSquareContentMv
PUBLIC IsTurn
PUBLIC MoveCheck

EXTERN BishopMove:PROTO
EXTERN KingMove:PROTO
EXTERN KnightMove:PROTO
EXTERN PawnMove:PROTO
EXTERN RookMove:PROTO
EXTERN QueenMove:PROTO
EXTERN SetRookTargetMove:PROTO

EXTERN BoardAdapter:PROTO
EXTERN GetSqrContent:PROTO

EXTERN moveBoard:BOARDSTRUCT
EXTERN movePass:MOVEMSG
.code
; @ Desc:		Determines if it is a player's turn
IsTurn PROC
; @ Params:		BYTE:	al		-	BOOL: TRUE if white turn, FALSE if black turn
;				BYTE:	ah		-	piece code of moving piece
; @ Return:		BYTE:	al		-	BOOL: TRUE if input corresponds with moving piec
	isBlackPiece ah
	XOR al, ah			; isBlackPiece and isWhite move must be opposite
	RET
IsTurn ENDP

; @ Desc:		Calls the move checking procedure for a piece
MoveCheck PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG struct
; @ Return:		BYTE:	al		-	TRUE if move is valid, else FALSE
	LOCAL mvCheck:MOVEMSG, ptrMvCheck:DWORD
	copyLocal SIZEOF MOVEMSG, eax, mvCheck
	MOV ptrMvCheck, eax

	MOV al, mvCheck.prevPc	; Set to lower case for switch cases below
	charToLower al			;
	
	CMP al, 'b'
	JZ bishopMv
	CMP al, 'n'
	JZ knightMv
	CMP al, 'p'
	JZ pawnMv
	CMP al, 'r'
	JZ rookMv
	CMP al, 'q'
	JZ queenMv
	CMP al, 'k'
	JZ kingMv
	MOV al, FALSE
	JMP done

	bishopMv:
		MOV eax, ptrMvCheck
		CALL BishopMove
		JMP checkDiscovery

	kingMv:
		MOV eax, ptrMvCheck
		CALL KingMove
		TEST al, TRUE	; If king move invalid, done
		JZ checkDiscovery
		MOV mvCheck.uMsg, BP_KINGCHECKED
		MOV al, mvCheck.prevPc
		MOV mvCheck.curPc, al
		copyStruct SIZEOF MOVEMSG, ptrMvCheck, OFFSET movePass
		MOV al, ADAPT_MOVEMSG
		CALL BoardAdapter
		XOR al, TRUE		; If check, then not valid and if not check, then valid
		JMP checkDiscovery

	knightMv:
		MOV eax, ptrMvCheck
		CALL KnightMove
		JMP checkDiscovery

	pawnMv:
		MOV eax, ptrMvCheck
		CALL PawnMove
		JMP checkDiscovery

	rookMv:
		MOV eax, ptrMvCheck
		CALL RookMove
		JMP checkDiscovery

	queenMv:
		MOV eax, ptrMvCheck
		CALL QueenMove
		JMP checkDiscovery

	checkDiscovery:
		TEST al, TRUE	; If not valid move, done
		JZ done			;
		copyStruct SIZEOF MOVEMSG, ptrMvCheck, OFFSET movePass
		MOV movePass.uMsg, BP_DISCOVERY
		getOpColorPiece movePass.prevPc, movePass.curPc
		MOV al, ADAPT_MOVEMSG
		CALL BoardAdapter
		XOR al, TRUE	; If is check, not valid and if not check, is valid
		TEST al, TRUE
		JZ done
		MOV al, mvCheck.prevPc
		charToLower al
		CMP al, 'r'
		JZ setRook
		CMP al, 'k'
		JNZ done
		setRook:
		MOV eax, ptrMvCheck
		CALL SetRookTargetMove
		MOV al, TRUE
		JMP done


	done:
	POP ebx
	RET
MoveCheck ENDP

; @ Desc:		Gets the content of a square specified by a board coord from moveBoard
GetSquareContentMv PROC
; @ Params:		WORD:	ax		-	a board coord
; @ Return:		BYTE:	al		-	a piece code
	PUSH OFFSET moveBoard
	CALL GetSqrContent
	RET
GetSquareContentMv ENDP
END