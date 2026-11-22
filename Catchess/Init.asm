INCLUDE Chess.inc
INCLUDE Config.inc
INCLUDE WndStructs.inc

PUBLIC Init

EXTERN InitBoard:PROTO
EXTERN prevHL:MOVESTRUCT

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-createsemaphorea
CreateSemaphoreA PROTO,		lpSemaphoreAttributes:DWORD,
							lInitialCounrd:DWORD,
							lMaximumCount:DWORD,
							lpName:DWORD

; Sources: https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-createthread
;		   https://learn.microsoft.com/en-us/windows/win32/procthread/creating-threads
CreateThread PROTO,		lpThreadAttributes:DWORD,\
						dwStackSize:DWORD,\
						lpStartAddress:DWORD,\
						lpParameter:DWORD,\
						dwCreationFlags:DWORD,\
						lpThreadId:DWORD

.data
								
.code
Init PROC
	INVOKE CreateSemaphoreA,	NULL,
								NULL,
								1,
								NULL
	
	PUSH eax		; Save sem handle
	INVOKE CreateThread,	NULL,\				; lpThreadAttributes
							NULL,\				; dwStackSize
							ADDR InitBoard,\	; lpStartAddress
							eax,\				; lpParameter
							NULL,\				; dwCreationFlags
							NULL				; lpThreadId
	POP eax			; Restore sem handle

	INVOKE WinMain,	NULL,
					NULL,
					NULL,
					NULL
	RET
Init ENDP

END Init