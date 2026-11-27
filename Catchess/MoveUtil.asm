INCLUDE Config.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
INCLUDE ChessMacros.inc
INCLUDE MoveStructs.inc

PUBLIC GetSquareContentMv
PUBLIC MoveCheck

EXTERN PawnMove:PROTO

EXTERN GetSqrContent:PROTO

EXTERN moveBoard:BOARDSTRUCT

.code

; @ Desc:		Calls the move checking procedure for a piece
MoveCheck PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG struct
; @ Return:		BYTE:	al		-	TRUE if move is valid, else FALSE
	LOCAL mvCheck:MOVEMSG, ptrMvCheck:DWORD
	copyLocal SIZEOF MOVEMSG, eax, mvCheck
	MOV ptrMvCheck, eax
	
	MOV al, mvCheck.prevPc
	charToLower al
	CMP al, 'p'
	JZ pawnMv
	MOV al, FALSE
	JMP done

	pawnMv:
		MOV eax, ptrMvCheck
		CALL PawnMove
		JMP done

	done:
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