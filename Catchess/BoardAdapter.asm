INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
INCLUDE ChessMacros.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc
INCLUDE WndStructs.inc
INCLUDE BoardStructs.inc
INCLUDE WndDef.inc
INCLUDE AdapterDef.inc
INCLUDE AdapterMacros.inc

PUBLIC BoardAdapter

PUBLIC boardBuf
PUBLIC wndBuf
PUBLIC pcImgAdapt

EXTERN wndPass:WNDMSG
EXTERN boardPass:BOARDMSG
EXTERN movePass:MOVEMSG
EXTERN checkPass:CHECKMSG

EXTERN moveBoard:BOARDSTRUCT

.data
boardBuf BOARDMSG <>		; Buffers for info that needs to be transfered. All mutations happen to these.
wndBuf WNDMSG <>			;	Copying to external adapt structs don at the end
checkBuf CHECKMSG <>
moveBuf		MOVEMSG		<>

; Array that holds the char representation of each piece on the board at the offset of the wnd image codes
pcImgAdapt BYTE NULL,'P','R','N','B','Q','K','p','r','n','b','q','k',0

.code
; @ Description: Converts a struct containing data to BOARDMSG format
BoardAdapter PROC
; @ Params:		DWORD:	[ebp + 8]	-	adapter code for type of MSG
;				PTR:	[ebp + 12]	-	ptr to a MSG struct	specified by the adapter code
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp
	MOV eax, [ebp + 8]		; Adapter code
	MOV esi, [ebp + 12]		; MSG struct ptr

	CMP al, ADAPT_WNDMSG
	JZ adaptWndMsg
	CMP al, ADAPT_MOVEMSG
	JZ adaptMoveMsg
	CMP al, ADAPT_CHECKMSG
	JZ adaptCheckMsg
	JMP done

	adaptWndMsg:
		copyStruct WNDMSG, wndPass, wndBuf
		CALL WndToBoard
		copyStruct BOARDMSG, boardBuf, boardPass
		JMP passBoardMsg
 
	adaptMoveMsg:
		copyStruct MOVEMSG, movePass, moveBuf
		CALL MoveToBoard
		copyStruct BOARDMSG, boardBuf, boardPass
		JMP passBoardMsg

	adaptCheckMsg:
		copyStruct CHECKMSG, checkPass, moveBuf
		CALL MoveToBoard
		copyStruct BOARDMSG, boardBuf, boardPass
		JMP passBoardMsg

	passBoardMsg:
		PUSH OFFSET boardPass
		CALL BoardProc
		CALL ReturnHandler
	
	done:
	RET
BoardAdapter ENDP

WndToBoard PROC
	MOV eax, wndBuf.uMsg
	MOV boardBuf.uMsg, eax

	wndToBoardBc SQR_LEN, wndBuf.curPt
	MOV boardBuf.curCoord, ax

	CMP wndBuf.uMsg, BP_UPDATESQR	; Prev coord only relevant for BP_MOVE
	JZ getBrush						; 
		wndToBoardBc SQR_LEN, wndBuf.prevPt
		MOV boardBuf.prevCoord, ax
		JMP done					; MV message only relevant for BP_UPDATESQR
	getBrush:						;
		MOV eax, wndBuf.br			;
		MOV boardBuf.mv, al			;
	
	done:
	RET
WndToBoard ENDP

MoveToBoard PROC
	copyStruct MOVEMSG, moveBuf, boardBuf
	RET
MoveToBoard ENDP

CheckToBoard PROC
	copyStruct CHECKMSG, checkBuf, boardBuf
	RET
CheckToBoard ENDP

; @ Desc:		Handles return values for select BP codes
ReturnHandler PROC
; @ Params:		DWORD:	eax		-	value specified by uMsg in input param
; @ Return:		DWORD:	eax		-	value specified by uMsg in input param
; @ Cases:		BP_TRACKEDMOVE:	
;					@ Cases:	-		DWORD:	al		-	TM_FWD2
;						@ Return	-	DWORD:	al		-	TM_FWD2
;										data from boardPass copied into movePass
	CMP boardPass.uMsg, BP_TRACKEDMOVE
	JZ trackedMove

	trackedMove:
		CMP al, TM_FWD2
		JZ fwd2
		JMP done

		fwd2:
			PUSH eax
			copyStruct BOARDMSG, boardPass, movePass
			POP eax
			JMP done

	done:
	RET
ReturnHandler ENDP

END