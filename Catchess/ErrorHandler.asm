INCLUDE Config.inc
INCLUDE Error.inc

.code
; @ Description:	Processses errors. If there is an error, calls ErrWnd to display a message box
;						and terminates the application
ErrorProc PROC
; @ Params:		eax					-	Error Code
;				DWORD: [esp + 8]	-	Value to be tested for error
; @ Return:		DWORD: eax			-	Value at [esp + 8] if no error, else terminate app
	PUSH ebp
	MOV esp, ebp

	POP ebp
	RET 4
ErrorProc ENDP

ErrWnd PROC

ErrWnd ENDP

END