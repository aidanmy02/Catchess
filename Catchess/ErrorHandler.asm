INCLUDE Config.inc
INCLUDE Chess.inc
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

	PUSH ebx
	MOV ebx, [ebp + 8]

	CMP al, ERRTYPE_SYSCALL
	JZ syscallErr

	syscallErr:
	CMP ebx, NULL			; All system calls that are used return null if there is an error
	JNZ done				;
	CMP ah, ERR_CREATE
	CMP ah, ERR_GETHANDLE
	CMP ah, ERR_CURSOR
	CMP ah, ERR_REGCLASS
	CMP ah, ERR_ADJRECT
	CMP ah, ERR_BEGINPAINT
	CMP ah, ERR_GETMSG
	CMP ah, ERR_DISPMSG

	done:
	POP ebx
	POP ebp
	RET 4
ErrorProc ENDP

ErrWnd PROC
	CMP ah, ERR_CREATE
	CMP ah, ERR_GETHANDLE
	CMP ah, ERR_CURSOR
	CMP ah, ERR_REGCLASS
	CMP ah, ERR_ADJRECT
	CMP ah, ERR_BEGINPAINT
	CMP ah, ERR_GETMSG
	CMP ah, ERR_DISPMSG

ErrWnd ENDP

END