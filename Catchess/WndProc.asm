INCLUDE Chess.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE AdapterDef.inc

EXTERN InitWnd:PROTO

.code
WinMain PROC, hInstance:DWORD, hPrevInstance:DWORD, lpCmdLine:DWORD, nShowCmd:DWORD
	CALL InitWnd
	INVOKE OldWinMain, hInstance, NULL, lpCmdLine, nShowCmd
	RET
WinMain ENDP
END WinMain