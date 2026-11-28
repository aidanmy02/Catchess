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
		copyStruct SIZEOF BOARDMSG, OFFSET boardPass, OFFSET boardBuf
		CALL BoardToMove
		copyStruct SIZEOF MOVEMSG, OFFSET moveBuf, OFFSET movePass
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
	copyStruct SIZEOF MOVEMSG, OFFSET boardBuf, OFFSET moveBuf
	RET
BoardToMove ENDP

END