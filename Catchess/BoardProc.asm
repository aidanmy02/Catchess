INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE Board.inc
INCLUDE BoardDef.inc
INCLUDE BoardStructs.inc

; Procedures
PUBLIC BoardProc

PUBLIC boardPass

EXTERN OldBoardProc:PROTO
EXTERN GetSqrContent:PROTO
EXTERN MoveAdapter:PROTO
EXTERN WndAdapter:PROTO
.data
; BOARDMSG structs
boardPass BOARDMSG <>

isWhiteMove		BYTE	TRUE	; Game starts on white move

.code
; @ Desc:		Entry point for board related operations and calls
BoardProc PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG struct
; @ Return:		VOID
	LOCAL bpMsg:BOARDMSG, ptrBpMsg:DWORD
	copyLocal SIZEOF BOARDMSG, eax, bpMsg
	MOV ptrBpMsg, eax

	CMP bpMsg.uMsg, BP_MOVE
	JZ checkMove
	CMP bpMsg.uMsg, BP_UPDATESQR
	JZ updateSqr
	JMP done

	checkMove:
		MOV bpMsg.uMsg, MP_MOVE		; Message for checking if move is valid
		MOVZX eax, bpMsg.curCoord		; Get square content
		CALL GetSqrContent
		MOV bpMsg.curPc, al
		MOV al, isWhiteMove
		MOV bpMsg.mv, al			; Pass whether it is white move or black move

		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL MoveAdapter			; Send move message to MoveProc
		CMP al, FALSE				; If not move, update square
		JZ notMove

		notMove:
			MOV bpMsg.mv, MV_ON		; Highlight square
			JMP updateSqr
		JMP done

	updateSqr:
		MOV bpMsg.uMsg, WM_PAINTSQR
		MOVZX eax, bpMsg.curCoord
		CALL GetSqrContent
		MOV bpMsg.curPc, al
		JMP sendToWndProc

	sendToWndProc:
		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter

	done:
	RET
BoardProc ENDP

END