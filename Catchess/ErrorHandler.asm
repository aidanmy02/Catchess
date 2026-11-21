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

	CMP al, ERRTYPE_SYSCALL
	JZ syscallErr

	syscallErr:
	CMP ah, ERR_CREATE
	CMP ah, ERR_GETHANDLE
	CMP ah, ERR_CURSOR
	CMP ah, ERR_REGCLASS
	CMP ah, ERR_ADJRECT
	CMP ah, ERR_BEGINPAINT
	CMP ah, ERR_GETMSG
	CMP ah, ERR_DISPMSG

	POP ebp
	RET 4
ErrorProc ENDP

ErrWnd PROC

ErrWnd ENDP

END