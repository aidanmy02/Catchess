INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
INCLUDE ChessMacros.inc
INCLUDE Macros.inc
INCLUDE Board.inc
INCLUDE BoardDef.inc
INCLUDE BoardMacros.inc
INCLUDE BoardStructs.inc

; Procedures
PUBLIC BoardProc

PUBLIC boardPass
EXTERN CheckAdapter:PROTO
EXTERN OldBoardProc:PROTO
EXTERN CheckStatus:PROTO
EXTERN GetCheck:PROTO
EXTERN GetCheckmate:PROTO
EXTERN GetMove:PROTO
EXTERN GetSqrContent:PROTO
EXTERN MoveAdapter:PROTO
EXTERN SetMove:PROTO
EXTERN SetSqrContent:PROTO
EXTERN SetTrackedMove:PROTO
EXTERN TrackedMoveHandler:PROTO
EXTERN UpdateTrackedMove:PROTO
EXTERN WndAdapter:PROTO
EXTERN board:BOARDSTRUCT
EXTERN checkBoard:BOARDSTRUCT
EXTERN moveBoard:BOARDSTRUCT

.data
; BOARDMSG structs
boardPass BOARDMSG <>

isWhiteMove		BYTE	TRUE	; Game starts on white move

.code
; @ Desc:		Entry point for board related operations and calls
BoardProc PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG struct
; @ Return:		DWORD:	eax		-	varies based on uMsg; if not listed below, VOID
; @ Cases:		BP_TRACKEDMOVE:
;					@ Return	-	tracked move code
	LOCAL bpMsg:BOARDMSG, ptrBpMsg:DWORD
	copyLocal SIZEOF BOARDMSG, eax, bpMsg
	MOV ptrBpMsg, eax

	CMP bpMsg.uMsg, BP_MOVE
	JZ checkMv
	CMP bpMsg.uMsg, BP_UPDATESQR
	JZ updateSqr
	CMP bpMsg.uMsg, BP_TRACKEDMOVE
	JZ trackedMv
	CMP bpMsg.uMsg, BP_CHECKSTATUS
	JZ checkStat
	CMP bpMsg.uMsg, BP_TESTCHECK
	JZ testCheck
	CMP bpMsg.uMsg, BP_CHECK
	JZ check
	CMP bpMsg.uMsg, BP_KINGCHECKED
	JZ kingChecked
	CMP bpMsg.uMsg, BP_DISCOVERY
	JZ discovery
	CMP bpMsg.uMsg, BP_ENPASSANT
	JZ enPassant
	CMP bpMsg.uMsg, BP_CASTLE
	JZ castle
	JMP done

	castle:
		updateBoard bpMsg.curCoord, bpMsg.curPc, OFFSET board
		updateBoard bpMsg.curCoord, bpMsg.curPc, OFFSET moveBoard
		updateBoard bpMsg.curCoord, bpMsg.curPc, OFFSET checkBoard
		updateBoard bpMsg.prevCoord, bpMsg.prevPc, OFFSET board
		updateBoard bpMsg.prevCoord, bpMsg.prevPc, OFFSET moveBoard
		updateBoard bpMsg.prevCoord, bpMsg.prevPc, OFFSET checkBoard
		MOV bpMsg.uMsg, WM_PAINTSQR
		MOV bpMsg.mv, MV_OFF
		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter
		MOV ax, bpMsg.prevCoord
		MOV bpMsg.curCoord, ax
		MOV al, bpMsg.prevPc
		MOV bpMsg.curPc, al
		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter
	JMP done

	checkMv:
		MOV eax, ptrBpMsg
		CALL GetMove
		TEST al, TRUE				; If not move, no update to board
		JZ done						;
		PUSH eax
		MOV eax, ptrBpMsg
		CALL UpdateTrackedMove		; Update tracking variables that are updated after each move
		POP eax
		CMP ah, FALSE				; If tracked move, call SetTrackedMove
		JZ setMv					;
			PUSH ptrBpMsg			; 
			CALL SetTrackedMove		;
		setMv:
			MOV al, bpMsg.prevPc
			charToLower al
			CMP al, 'p'
			JNZ notPromotion
			CMP bpMsg.curCoord.y, 8
			JZ promote
			CMP bpMsg.curCoord.y, 1
			JNZ notPromotion
			promote:
				MOV al, WQUEEN
				getSameColorPiece bpMsg.prevPc, al
				MOV bpMsg.prevPc, al
			notPromotion:
			MOV eax, ptrBpMsg		; Set move
			CALL SetMove			;
			MOV eax, ptrBpMsg		; Get check status for opposite color king after move
			CALL GetCheck			;
			TEST al, TRUE
			JZ done
			LEA eax, bpMsg
			CALL GetCheckmate
		JMP done
			
	checkStat:
		MOV eax, ptrBpMsg
		CALL CheckStatus
	JMP done

	check:
		MOV bpMsg.mv, MV_CHECK
		JMP updateSqr

	discovery:
		XOR ax, ax
		updateBoard bpMsg.curCoord, bpMsg.prevPc, OFFSET checkBoard
		updateBoard bpMsg.prevCoord, ax, OFFSET checkBoard
		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		MOV boardPass.uMsg, CP_DISCOVERY
		MOV al, WKING
		getOpColorPiece bpMsg.prevPc, al
		MOV boardPass.curPc, al
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		updateBoard bpMsg.curCoord, bpMsg.curPc, OFFSET checkBoard
		updateBoard bpMsg.prevCoord, bpMsg.prevPc, OFFSET checkBoard
	JMP done

	enPassant:
		XOR ax, ax				; Set square content on boards to null
		updateBoard bpMsg.curCoord, ax, OFFSET board
		updateBoard bpMsg.curCoord, ax, OFFSET moveBoard
		updateBoard bpMsg.curCoord, ax, OFFSET checkBoard
		MOV bpMsg.mv, MV_OFF
		JMP updateSqr
		
	kingChecked:
		XOR ax, ax
		updateBoard bpMsg.prevCoord, ax, OFFSET checkBoard
		MOV bpMsg.uMsg, CP_KINGCHECKED
		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		PUSH eax
		updateBoard bpMsg.prevCoord, bpMsg.prevPc, OFFSET checkBoard
		POP eax
    JMP done

	testCheck:
		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		MOV boardPass.uMsg, CP_KINGPOS
		MOV al, WKING
		getSameColorPiece bpMsg.prevPc, al
		MOV boardPass.curPc, al
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		PUSH eax
		XOR ax, ax
		updateBoard bpMsg.curCoord, bpMsg.prevPc, OFFSET checkBoard
		updateBoard bpMsg.prevCoord, ax, OFFSET checkBoard
		copyStruct SIZEOF BOARDMSG, ptrBpMsg, OFFSET boardPass
		POP eax
		MOV boardPass.uMsg, CP_KINGCHECKED
		MOV boardPass.curCoord, ax
		MOV al, WKING
		getSameColorPiece bpMsg.prevPc, al
		MOV boardPass.curPc, al
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		updateBoard bpMsg.curCoord, bpMsg.curPc, OFFSET checkBoard
		updateBoard bpMsg.prevCoord, bpMsg.prevPc, OFFSET checkBoard
	JMP done

	trackedMv:
		MOV eax, ptrBpMsg
		CALL TrackedMoveHandler
		JMP done

	updateSqr:
		MOV bpMsg.uMsg, WM_PAINTSQR
		MOVZX eax, bpMsg.curCoord
		PUSH OFFSET board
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