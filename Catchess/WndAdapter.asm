INCLUDE Config.inc
INCLUDE AdapterMacros.inc
INCLUDE Chess.inc
INCLUDE ChessMacros.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE BoardStructs.inc
INCLUDE BoardDef.inc
INCLUDE AdapterDef.inc

EXTERN boardBuf:BOARDMSG
EXTERN boardPass:BOARDMSG
EXTERN wndBuf:WNDMSG
EXTERN wndPass:WNDMSG
EXTERN pcImgAdapt:BYTE
PUBLIC WndAdapter
.code
; @ Desc:		Converts a struct containing data to WNDMSG format
WndAdapter PROC
; @ Params:		BYTE:	al			-	Contains code for the type of struct to be converted
; @ Return:		VOID
	

	CMP al, ADAPT_BOARDMSG
	JZ adaptBoardMsg
	JMP done
	adaptBoardMsg:
		copyStruct SIZEOF BOARDMSG, OFFSET boardPass, OFFSET boardBuf
		;CALL BoardToWnd
		JMP done

	done:
	RET
WndAdapter ENDP

; @ Desc:		Converts board compatible data to wnd compatible data
BoardToWnd PROC
	MOVZX eax, boardBuf.coord.x
	MOVZX ebx, boardBuf.coord.y
	boardToWndPt SQR_LEN, eax, ebx
	MOV wndBuf.pt, eax

	boardToWndImg boardBuf.pc
	MOV wndBuf.img, eax

	boardToWndBr boardBuf.mv, boardBuf.coord
	MOV wndBuf.br, eax
	RET
BoardToWnd ENDP

; @ Desc:		Gets the color of a square
GetSquareColor PROC
; @ Params:		WORD:	ax	-	board coord
; @ Return:		BYTE:	al	-	color code
	PUSH edx
	PUSH ebx

	ADD al, ah
	MOV ebx, 2
	DIV bl
	CMP al, 0
	JNZ whiteSqr

	MOV al, BLACK
	JMP done

	whiteSqr:
		MOV al, WHITE

	done:
	POP ebx
	POP edx
	RET
GetSquareColor ENDP

END