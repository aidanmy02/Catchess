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
; @ Params:		BYTE:	al			-	Contains code for the type of struct to be converted
;				WNDMSG:	wndPass		-	Contains data
; @ Return:		VOID
	CMP al, ADAPT_WNDMSG
	JZ adaptWndMsg
	CMP al, ADAPT_MOVEMSG
	JZ adaptMoveMsg
	CMP al, ADAPT_CHECKMSG
	JZ adaptCheckMsg
	JMP done

	adaptWndMsg:
		copyStruct SIZEOF WNDMSG, OFFSET wndPass, OFFSET wndBuf
		CALL WndToBoard
		copyStruct SIZEOF BOARDMSG, OFFSET boardBuf, OFFSET boardPass
		JMP passBoardMsg
 
	adaptMoveMsg:
		copyStruct SIZEOF MOVEMSG, OFFSET movePass, OFFSET moveBuf
		CALL MoveToBoard
		copyStruct SIZEOF BOARDMSG, OFFSET boardBuf, OFFSET boardPass
		JMP passBoardMsg

	adaptCheckMsg:
		copyStruct SIZEOF CHECKMSG, OFFSET checkPass, OFFSET moveBuf
		CALL MoveToBoard
		copyStruct SIZEOF BOARDMSG, OFFSET boardBuf, OFFSET boardPass
		JMP passBoardMsg

	passBoardMsg:
		MOV eax, OFFSET boardPass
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
	copyStruct SIZEOF MOVEMSG, OFFSET moveBuf, OFFSET boardBuf
	RET
MoveToBoard ENDP

CheckToBoard PROC
	copyStruct SIZEOF CHECKMSG, OFFSET checkBuf, OFFSET boardBuf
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
			copyStruct SIZEOF BOARDMSG, OFFSET boardPass, OFFSET movePass
			POP eax
			JMP done

	done:
	RET
ReturnHandler ENDP

END