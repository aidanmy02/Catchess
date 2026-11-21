INCLUDE Config.inc
INCLUDE Error.inc

.code
; @ Description:	Processses errors. If there is an error, calls ErrWnd to display a message box
;						and terminates the application
ErrorProc PROC
; @ Params:		BYTE:	al			-	Error type (e.g. syscall error)
;				BYTE:	ah			-	Error code
;				DWORD:	[esp + 8]	-	Value to be tested for error
; @ Return:		DWORD:	eax			-	Value at [esp + 8] if no error, else terminate app
	PUSH ebp
	MOV esp, ebp
	CMP al, ERR_CREATE
	CMP al, ERR_GETHANDLE
	CMP al, ERR_CURSOR
	CMP al, ERR_REGCLASS
	CMP al, ERR_ADJRECT
	CMP al, ERR_BEGINPAINT
	CMP al, ERR_GETMSG
	CMP al, ERR_DISPMSG

	POP ebp
	RET 4
ErrorProc ENDP

ErrWnd PROC

ErrWnd ENDP

END