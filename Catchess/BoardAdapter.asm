INCLUDE Chess.inc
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

.data
boardBuf BOARDMSG <>		; Buffers for info that needs to be transfered. All mutations happen to these.
wndBuf WNDMSG <>			;	Copying to external adapt structs don at the end

; Array that holds the char representation of each piece on the board at the offset of the wnd image codes
pcImgAdapt BYTE NULL,'P','R','N','B','Q','K','p','r','n','b','q','k',0

.code
; @ Description: Converts a struct containing data to BOARDMSG format
BoardAdapter PROC
; @ Params:		BYTE:	al			-	Contains code for the type of struct to be converted
;				DWORD:	[esp + 4]	-	Pointer for struct to be converted
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp

	PUSH esi
	MOV esi, [ebp + 8]

	CMP al, ADAPT_WNDMSG
	JZ adaptWndMsg
	CMP al, ADAPT_MOVEMSG
	JZ adaptMoveMsg

	adaptWndMsg:
		copyStruct SIZEOF WNDMSG, esi, OFFSET wndBuf
		CALL WndToBoard
		JMP done

	adaptMoveMsg:
		moveToBoard esi, edi
		JMP done

	done:
	POP esi
	POP ebp
	RET 4
BoardAdapter ENDP

WndToBoard PROC 
	wndToBoardBc SQR_LEN, wndBuf.pt
	MOV boardBuf.coord, ax

	wndToBoardPc wndBuf.img
	MOV boardBuf.pc, al
	RET
WndToBoard ENDP

END