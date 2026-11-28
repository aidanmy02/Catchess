INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE MoveStructs.inc
EXTERN OldMoveProc:PROTO

PUBLIC MoveProc

PUBLIC moveBoard

EXTERN MoveCheck:PROTO

EXTERN BoardAdapter:PROTO

EXTERN movePass:MOVEMSG

.data
moveBoard	BOARDSTRUCT		<>		; Mirrors the board in BoardPrco

.code
; @ Desc:		Entry point for all move related operations and calls
MoveProc PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG struct
; @ Return:		BYTE:	al		-	TRUE if move is valid, else FALSE
; @ Return:		BYTE:	ah		-	TRUE if special case, else FALSE
	LOCAL mvMsg:MOVEMSG, ptrMvMsg:DWORD
	copyLocal SIZEOF MOVEMSG, eax, mvMsg
	MOV ptrMvMsg, eax

	CMP mvMsg.uMsg, MP_MOVE
	JZ mv
	CMP mvMsg.uMsg, MP_TRACKEDMOVE
	JZ trackedMv

	mv:
		MOV eax, ptrMvMsg
		CALL MoveCheck
		JMP done

	trackedMv:
		MOV mvMsg.uMsg, BP_TRACKEDMOVE
		copyStruct SIZEOF MOVEMSG, ptrMvMsg, OFFSET movePass
		MOV al, ADAPT_MOVEMSG
		CALL BoardAdapter
		JMP done

	done:
	RET
MoveProc ENDP

END