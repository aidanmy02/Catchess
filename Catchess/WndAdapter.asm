INCLUDE Chess.inc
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
; @ Description: Converts a struct containing data to WNDMSG format
WndAdapter PROC
; @ Params:		BYTE:	al			-	Contains code for the type of struct to be converted
;				DWORD:	[esp + 4]	-	Pointer for struct to be converted
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp

	PUSH esi
	MOV esi, [ebp + 8]

	done:
	POP ebp
	RET
WndAdapter ENDP
END