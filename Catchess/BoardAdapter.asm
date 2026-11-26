INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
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

.data
boardBuf BOARDMSG <>		; Buffers for info that needs to be transfered. All mutations happen to these.
wndBuf WNDMSG <>			;	Copying to external adapt structs don at the end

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

	adaptWndMsg:
		copyStruct SIZEOF WNDMSG, OFFSET wndPass, OFFSET wndBuf
		CALL WndToBoard
		copyStruct SIZEOF BOARDMSG, OFFSET boardPass, OFFSET boardBuf
		JMP passBoardMsg
 
	adaptMoveMsg:
		moveToBoard esi, edi
		JMP done

	passBoardMsg:
		MOV eax, OFFSET boardPass
		CALL BoardProc
	done:
	POP esi
	POP ebp
	RET 4
BoardAdapter ENDP

WndToBoard PROC
	MOV eax, wndBuf.uMsg
	MOV boardBuf.uMsg, eax

	wndToBoardBc SQR_LEN, wndBuf.pt
	MOV boardBuf.coord, ax

	CMP wndBuf.uMsg, BP_UPDATESQR	; If just update square, set move message based on wndPass.img
	JNZ done						;
		MOV eax, wndBuf.br
		MOV boardBuf.mv, al
	done:
	RET
WndToBoard ENDP

END