INCLUDE Chess.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE AdapterDef.inc

PUBLIC wndPass

EXTERN InitWnd:PROTO
EXTERN PaintSquare:PROTO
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

; Brush handles
hWhiteBr		DWORD	?
hBlackBr		DWORD	?
hHLBr			DWORD	?
hCheckHLBr		DWORD	?
hCheckMateHLBr	DWORD	?

.code
WinMain PROC, hInstance:DWORD, hPrevInstance:DWORD, lpCmdLine:DWORD, nShowCmd:DWORD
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
	CMP eax, WM_PAINTSQR
	JZ paintSqr
	JMP wpSys
	INVOKE OldWndProc, hWnd, uMsg, wParam, lParam
	JMP done
	
	paintSqr:
	PUSH wParam
	CALL PaintSquare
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