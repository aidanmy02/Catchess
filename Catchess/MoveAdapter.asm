INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE AdapterMacros.inc
INCLUDE BoardDef.inc
INCLUDE BoardStructs.inc
INCLUDE ChessMacros.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC movePass
PUBLIC MoveAdapter

EXTERN MoveProc:PROTO
EXTERN boardPass:BOARDMSG

.data
movePass	MOVEMSG		<>

boardBuf	BOARDMSG	<>
moveBuf		MOVEMSG		<>
.code
; @ Desc:		Access point for other modules to move related operations and calls
MoveAdapter PROC
; @ Params:		BYTE:	al		-	Code for the type of struct to be converted
; @ Return:		VOID
	CMP al, ADAPT_BOARDMSG
	JZ adaptBoardMsg
	JMP done

	adaptBoardMsg:
		copyStruct BOARDMSG, boardPass, boardBuf
		CALL BoardToMove
		copyStruct MOVEMSG, moveBuf, movePass
		JMP sendMoveMsg

	sendMoveMsg:
		MOV eax, OFFSET movePass
		CALL MoveProc
		JMP done

	done:
	RET
MoveAdapter ENDP

; @ Desc:		Converts board compatible data to move compatible data
BoardToMove PROC
; @ Params:		NONE
; @ Return:		VOID
	copyStruct MOVEMSG, boardBuf, moveBuf
	RET
BoardToMove ENDP

END