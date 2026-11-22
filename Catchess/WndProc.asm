INCLUDE Chess.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE AdapterDef.inc

EXTERN InitWnd:PROTO

.code
WinMain PROC, hInstance:DWORD, hPrevInstance:DWORD, lpCmdLine:DWORD, nShowCmd:DWORD
	MOV eax, OFFSET WndProc
	CALL InitWnd
	INVOKE OldWinMain, hInstance, NULL, lpCmdLine, nShowCmd
	RET
WinMain ENDP

WndProc PROC, hWnd:DWORD, wpUMsg:DWORD, wpWParam:DWORD, wpLParam:DWORD

	RET
WndProc ENDP

END