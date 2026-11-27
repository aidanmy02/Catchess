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
EXTERN CheckMove:PROTO
EXTERN GetSqrContent:PROTO
EXTERN MoveAdapter:PROTO
EXTERN SetMove:PROTO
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
	JZ checkMv
	CMP bpMsg.uMsg, BP_UPDATESQR
	JZ updateSqr
	JMP done

	checkMv:
		MOV eax, ptrBpMsg
		CALL CheckMove
		CMP al, FALSE				; If not move, update square
		JZ notMove
		TEST al, TRUE				; If not move, no update to board
		JZ done
		MOV eax, ptrBpMsg
		CALL SetMove
		notMove:
			MOV bpMsg.mv, MV_ON		; Highlight square
			JMP updateSqr
		JMP done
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