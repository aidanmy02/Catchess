INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE AdapterDef.inc

PUBLIC wndPass

EXTERN LClickHandler:PROTO
EXTERN InitWnd:PROTO
EXTERN PaintSquare:PROTO
EXTERN PaintPiece:PROTO
OldWndProc PROTO, wpHWnd:DWORD, wpUMsg:DWORD, wpWParam:DWORD, wpLParam:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-dispatchmessage
DispatchMessageA PROTO,	lpMsg:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-getmessage
GetMessageA PROTO,		lpMsg:DWORD,\
						hWnd:DWORD,\
						wMsgFilterMin:DWORD,\
						wMsgFilterMax:DWORD

.data
msg MSGSTRUCT <>	; MSGSTRUCT for WinMain message loop
; WNDMSG structs
wndPass WNDMSG <>


.code
WinMain PROC, hInstance:DWORD, hPrevInstance:DWORD, lpCmdLine:DWORD, nShowCmd:DWORD
	CMP hPrevInstance, NULL
	JNZ msgLoop
	PUSH eax
	MOV eax, OFFSET WndProc
	CALL InitWnd
	
	msgLoop:
		INVOKE GetMessageA,			ADDR msg,		; lpMsg
									hWndMain,		; hWnd
									NULL,			; wMsgFilterMin
									NULL			; wMsgFilterMax
		
		INVOKE DispatchMessageA,	ADDR msg		; lpMsg
	JMP msgLoop
	
	RET
WinMain ENDP

WndProc PROC, hWnd:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD
	MOV eax, uMsg
	CMP eax, WM_LBUTTONDOWN
	JZ lClick
	CMP eax, WM_PAINTSQR
	JZ paintSqr
	CMP eax, WM_DESTROY
	JZ destroy
	JMP wpSys
	INVOKE OldWndProc, hWnd, uMsg, wParam, lParam
	JMP done
	
	lClick:
		MOV eax, lParam
		CALL LClickHandler
		JMP done

	paintSqr:
		INVOKE GetDC,		hWndMain
		PUSHREG < eax, eax, eax >		; For PaintSquare, PaintPiece, and ReleaseDC
		MOV eax, wParam
		CALL PaintSquare
		CALL PaintPiece
		POP eax							; DC
		INVOKE ReleaseDC,	hWndMain,	; hWnd
							eax			; hDC
		JMP done

	destroy:
		INVOKE ExitProcess, NULL
		JMP done

	wpSys:
		INVOKE DefWindowProcA,	hWnd,\		; hWnd
								uMsg,\		; uMsg
								wParam,\	; wParam
								lParam		; lParam
	done:
	RET
WndProc ENDP

END