INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE Error.inc
INCLUDE ErrorMsgs.inc

PUBLIC ErrorProc

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-messageboxa					;
MessageBoxA PROTO,		hWnd:DWORD,\
						lpTEXT:DWORD,\
						lpCaption:DWORD,\
						uType:DWORD

.data
buf BYTE 128 DUP(0)

.code
; @ Description:	Processses errors. If there is an error, calls ErrWnd to display a message box
;						and terminates the application
ErrorProc PROC
; @ Params:		BYTE:	al			-	Error type (e.g. syscall error)
;				BYTE:	ah			-	Error code
;				DWORD:	[esp + 8]	-	Value to be tested for error
; @ Return:		DWORD:	eax			-	Value at [esp + 8] if no error, else terminate app
	PUSH ebp
	MOV ebp, esp

	PUSH ebx
	MOV ebx, [ebp + 8]

	CMP al, ERRTYPE_SYSCALL
	JZ syscallErr


	syscallErr:
		CMP ebx, NULL			; All system calls that are used return null if there is an error
		JNZ done				;
		CALL ErrorPost
		JMP done



	done:
	MOV eax, ebx	; Return value
	POP ebx
	POP ebp
	RET 4
ErrorProc ENDP

; @ Description:	Displays a message box with the error type if there is an error
ErrorPost PROC
; @ Params:		BYTE:	al			-	Error type (e.g. syscall error)
;				BYTE:	ah			-	Error code
; @ Return:		VOID:				-	Terminates program
	CMP al, ERRTYPE_SYSCALL
	JZ syscallErr

	syscallErr:
	CMP ah, ERR_CREATE
	JZ errCreate
	CMP ah, ERR_GETHANDLE
	JZ errGetHandle
	CMP ah, ERR_LOADCURSOR
	JZ errLoadCursor
	CMP ah, ERR_REGCLASS
	JZ errRegClass
	CMP ah, ERR_ADJRECT
	JZ errAdjRect
	CMP ah, ERR_BEGINPAINT
	JZ errBeginPaint
	CMP ah, ERR_GETMSG
	JZ errGetMsg
	CMP ah, ERR_DISPMSG
	JZ errDispMsg

	MOV eax, OFFSET defaultErrMsg	; Unknown error
	JMP postErr						;

	errCreate:
		MOV eax, OFFSET createErrMsg
		JMP postErr
	errGetHandle:
		MOV eax, OFFSET getHandleErrMsg
		JMP postErr
	errLoadCursor:
		MOV eax, OFFSET loadCursorErrMsg
		JMP postErr
	errRegClass:
		MOV eax, OFFSET regClassErrMsg
		JMP postErr
	errAdjRect:
		MOV eax, OFFSET adjRectErrMsg
		JMP postErr
	errBeginPaint:
		MOV eax, OFFSET beginPaintErrMsg
		JMP postErr
	errGetMsg:
		MOV eax, OFFSET getMsgErrMsg
		JMP postErr
	errDispMsg:
		MOV eax, OFFSET dispMsgErrMsg
		JMP postErr
	
	postErr:
		INVOKE MessageBoxA,		NULL,			; hWnd
								eax,			; lpText
								ADDR errTitle,	; lpCaption
								NULL			; uType

	RET
ErrorPost ENDP

END