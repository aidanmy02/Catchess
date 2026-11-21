INCLUDE Chess.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE AdapterDef.inc

.code
WinMain PROC, hInstance:DWORD, hPrevInstance:DWORD, lpCmdLine:DWORD, nShowCmd:DWORD
	INVOKE OldWinMain, hInstance, hPrevInstance, lpCmdLine, nShowCmd
	RET
WinMain ENDP
END