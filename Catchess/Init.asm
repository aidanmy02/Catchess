INCLUDE Chess.inc

.data?
status DWORD ?

.code
init PROC
	PUSH ebp
	MOV ebp, esp

	INVOKE OldWinMain,		NULL,\				; hInstance
						NULL,\				; hPrevInstance
						NULL,\				; lpCmdLine
						SW_SHOWDEFAULT		; nShowCmd
	MOV status, eax
	POP ebp
	RET
init ENDP

END