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
EXTERN WndAdapter:PROTO
.data
; BOARDMSG structs
boardPass BOARDMSG <>

.code
; @ Desc:		Entry point for board related operations and calls
BoardProc PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG struct
; @ Return:		VOID
	LOCAL bpMsg:BOARDMSG
	PUSH esi
	MOV esi, eax
	LEA edi, bpMsg
	copyStruct SIZEOF BOARDMSG, esi, edi

	CMP bpMsg.uMsg, BP_MOVE
	JZ checkMove
	CMP bpMsg.uMsg, BP_UPDATESQR
	JZ updateSqr
	JMP done

	checkMove:
		MOVZX eax, bpMsg.coord
		CALL GetSqrContent
		MOV bpMsg.pc, al
		copyStruct SIZEOF BOARDMSG, edi, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		JMP done

	updateSqr:
		MOV bpMsg.uMsg, WM_PAINTSQR
		MOVZX eax, bpMsg.coord
		CALL GetSqrContent
		MOV bpMsg.pc, al
		JMP sendToWndProc

	sendToWndProc:
		copyStruct SIZEOF BOARDMSG, edi, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter

	done:
	POP esi
	RET
BoardProc ENDP

END