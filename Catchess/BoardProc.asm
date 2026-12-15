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
; @ Params:		PTR:	[ebp + 8]		-	ptr to a BOARDMSG struct
; @ Return:		DWORD:	eax				-	varies based on uMsg; if not listed below, VOID
; @ Cases:		BP_TRACKEDMOVE:
;					@ Return	-	tracked move code
	LOCAL bMsg:BOARDMSG, ptrBMsg:DWORD
	
	PUSH ebp
	MOV ebp, esp
	MOV eax, [ebp + 8]		; Get ptr to BOARDMSG param

	copyStruct BOARDMSG, [eax], bMsg

	CMP bMsg.uMsg, BP_MOVE
	JZ checkMv
	CMP bMsg.uMsg, BP_UPDATESQR
	JZ updateSqr
	CMP bMsg.uMsg, BP_TRACKEDMOVE
	JZ trackedMv
	CMP bMsg.uMsg, BP_CHECKSTATUS
	JZ checkStat
	CMP bMsg.uMsg, BP_TESTCHECK
	JZ testCheck
	CMP bMsg.uMsg, BP_CHECK
	JZ check
	CMP bMsg.uMsg, BP_KINGCHECKED
	JZ kingChecked
	CMP bMsg.uMsg, BP_DISCOVERY
	JZ discovery
	CMP bMsg.uMsg, BP_ENPASSANT
	JZ enPassant
	CMP bMsg.uMsg, BP_CASTLE
	JZ castle
	JMP done

	castle:
		updateBoard bMsg.curCoord, bMsg.curPc, OFFSET board
		updateBoard bMsg.curCoord, bMsg.curPc, OFFSET moveBoard
		updateBoard bMsg.curCoord, bMsg.curPc, OFFSET checkBoard
		updateBoard bMsg.prevCoord, bMsg.prevPc, OFFSET board
		updateBoard bMsg.prevCoord, bMsg.prevPc, OFFSET moveBoard
		updateBoard bMsg.prevCoord, bMsg.prevPc, OFFSET checkBoard
		MOV bMsg.uMsg, WM_PAINTSQR
		MOV bMsg.mv, MV_OFF
		copyStruct BOARDMSG, bMsg, boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter
		MOV ax, bMsg.prevCoord
		MOV bMsg.curCoord, ax
		MOV al, bMsg.prevPc
		MOV bMsg.curPc, al
		copyStruct BOARDMSG, bMsg, boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter
	JMP done

	checkMv:
		MOV eax, ptrBMsg
		CALL GetMove
		TEST al, TRUE				; If not move, no update to board
		JZ done						;
		PUSH eax
		MOV eax, ptrBMsg
		CALL UpdateTrackedMove		; Update tracking variables that are updated after each move
		POP eax
		CMP ah, FALSE				; If tracked move, call SetTrackedMove
		JZ setMv					;
			PUSH ptrBMsg			; 
			CALL SetTrackedMove		;
		setMv:
			MOV al, bMsg.prevPc
			charToLower al
			CMP al, 'p'
			JNZ notPromotion
			CMP bMsg.curCoord.y, 8
			JZ promote
			CMP bMsg.curCoord.y, 1
			JNZ notPromotion
			promote:
				MOV al, WQUEEN
				getSameColorPiece bMsg.prevPc, al
				MOV bMsg.prevPc, al
			notPromotion:
			MOV eax, ptrBMsg		; Set move
			CALL SetMove			;
			PUSH ptrBMsg		; Get check status for opposite color king after move
			CALL GetCheck			;
			TEST al, TRUE
			JZ done
			PUSH ptrBMsg
			CALL GetCheckmate
		JMP done
			
	checkStat:
		MOV eax, ptrBMsg
		CALL CheckStatus
	JMP done

	check:
		MOV bMsg.mv, MV_CHECK
		JMP updateSqr

	discovery:
		XOR ax, ax
		updateBoard bMsg.curCoord, bMsg.prevPc, OFFSET checkBoard
		updateBoard bMsg.prevCoord, ax, OFFSET checkBoard
		copyStruct BOARDMSG, bMsg, boardPass
		MOV boardPass.uMsg, CP_DISCOVERY
		MOV al, WKING
		getOpColorPiece bMsg.prevPc, al
		MOV boardPass.curPc, al
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		updateBoard bMsg.curCoord, bMsg.curPc, OFFSET checkBoard
		updateBoard bMsg.prevCoord, bMsg.prevPc, OFFSET checkBoard
	JMP done

	enPassant:
		XOR ax, ax				; Set square content on boards to null
		updateBoard bMsg.curCoord, ax, OFFSET board
		updateBoard bMsg.curCoord, ax, OFFSET moveBoard
		updateBoard bMsg.curCoord, ax, OFFSET checkBoard
		MOV bMsg.mv, MV_OFF
		JMP updateSqr
		
	kingChecked:
		XOR ax, ax
		updateBoard bMsg.prevCoord, ax, OFFSET checkBoard
		MOV bMsg.uMsg, CP_KINGCHECKED
		copyStruct BOARDMSG, bMsg, boardPass
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		PUSH eax
		updateBoard bMsg.prevCoord, bMsg.prevPc, OFFSET checkBoard
		POP eax
    JMP done

	testCheck:
		copyStruct BOARDMSG, bMsg, boardPass
		MOV boardPass.uMsg, CP_KINGPOS
		MOV al, WKING
		getSameColorPiece bMsg.prevPc, al
		MOV boardPass.curPc, al
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		PUSH eax
		XOR ax, ax
		updateBoard bMsg.curCoord, bMsg.prevPc, OFFSET checkBoard
		updateBoard bMsg.prevCoord, ax, OFFSET checkBoard
		copyStruct BOARDMSG, bMsg, boardPass
		POP eax
		MOV boardPass.uMsg, CP_KINGCHECKED
		MOV boardPass.curCoord, ax
		MOV al, WKING
		getSameColorPiece bMsg.prevPc, al
		MOV boardPass.curPc, al
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		updateBoard bMsg.curCoord, bMsg.curPc, OFFSET checkBoard
		updateBoard bMsg.prevCoord, bMsg.prevPc, OFFSET checkBoard
	JMP done

	trackedMv:
		MOV eax, ptrBMsg
		CALL TrackedMoveHandler
		JMP done

	updateSqr:
		MOV bMsg.uMsg, WM_PAINTSQR
		MOVZX eax, bMsg.curCoord
		PUSH OFFSET board
		CALL GetSqrContent
		MOV bMsg.curPc, al
		JMP sendToWndProc

	sendToWndProc:
		copyStruct BOARDMSG, bMsg, boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter

	done:
	RET
BoardProc ENDP

END