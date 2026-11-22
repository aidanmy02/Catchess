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

.code
; @ Desc:		Converts a struct containing data to WNDMSG format
WndAdapter PROC
; @ Params:		BYTE:	al			-	Contains code for the type of struct to be converted
;				DWORD:	[esp + 4]	-	Pointer for struct to be converted
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp

	PUSH esi
	MOV esi, [ebp + 8]

	CMP al, ADAPT_BOARDMSG
	JZ adaptBoardMsg

	adaptBoardMsg:
		copyStruct SIZEOF BOARDMSG, esi, OFFSET boardBuf
		CALL BoardToWnd
		JMP done

	done:
	POP ebp
	RET
WndAdapter ENDP

; @ Desc:		Converts board compatible data to wnd compatible data
BoardToWnd PROC
	boardToWndPt SQR_LEN, boardBuf.coord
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