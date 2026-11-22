INCLUDE Chess.inc
INCLUDE ChessMacros.inc
INCLUDE Config.inc
INCLUDE Error.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc

PUBLIC InitWnd
EXTERN OldInitWnd:PROTO


.data
className BYTE "Catchess", 0			; class name for RegisterClassA
wndName EQU className					; window name for CreateWindowExA
wc WNDCLASSEXA <SIZEOF WNDCLASSEXA>		; WNDCLASS struct for RegisterClassA

.code
; @ Desc:		Initializes all necessary componenets for the window
InitWnd PROC
; @ Params:		DWORD:	eax		-	Pointer to the WndProc procedure
; @ Return:		VOID
	CALL CreateWnd
	RET
InitWnd ENDP

; @ Desc:		Registers and creates window
CreateWnd PROC
; @ Params:		DWORD:	eax		-	Pointer to the WndProc procedure
; @ Return:		VOID
	INVOKE GetModuleHandleA, NULL					; lpModuleName
	checkError ERRTYPE_SYSCALL, ERR_GETHANDLE
	MOV wc.hInstance, eax							; Set hInstance from result of GetModuleHandleA

	INVOKE LoadCursorA, NULL,\						; hInstance
						IDC_ARROW					; lpCursorName
	checkError ERRTYPE_SYSCALL, ERR_LOADCURSOR
	MOV wc.hCursor, eax								; Set cursor from result of LoadCursorA

	CALL OldInitWnd
	RET
CreateWnd ENDP
END