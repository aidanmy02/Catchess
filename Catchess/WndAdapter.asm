INCLUDE Config.inc
INCLUDE AdapterMacros.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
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

; Source: https://learn.microsoft.com/en-us/cpp/c-runtime-library/lock?view=msvc-170
SendMessageA PROTO,		hWnd:DWORD,\
						Msg:DWORD,\
						wParam:DWORD,\
						lParam:DWORD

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
		CALL BoardToWnd
		copyStruct SIZEOF WNDMSG, OFFSET wndBuf, OFFSET wndPass
		JMP sendMsg

	sendMsg:
		PUSHAD
		INVOKE SendMessageA,	hWndMain,		; hWnd
								wndPass.uMsg,	; uMsg
								ADDR wndPass,	; wParam
								NULL
		POPAD

	done:
	RET
WndAdapter ENDP

; @ Desc:		Converts board compatible data to wnd compatible data
BoardToWnd PROC
	MOV eax, boardBuf.uMsg
	MOV wndBuf.uMsg, eax

	PUSH ebx
	MOVZX eax, boardBuf.curCoord.x
	MOVZX ebx, boardBuf.curCoord.y
	boardToWndPt SQR_LEN, eax, ebx
	MOV wndBuf.curPt, eax
	POP ebx

	boardToWndImg boardBuf.curPc
	MOV wndBuf.img, eax

	boardToWndBr boardBuf.mv, boardBuf.curCoord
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
	TEST al, 1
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