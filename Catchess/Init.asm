INCLUDE Chess.inc
INCLUDE Config.inc

PUBLIC Init

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-createsemaphorea
CreateSemaphoreA PROTO,		lpSemaphoreAttributes:DWORD,
							lInitialCounrd:DWORD,
							lMaximumCount:DWORD,
							lpName:DWORD

.data
								
.code
Init PROC
	INVOKE CreateSemaphoreA,	NULL,
								NULL,
								1,
								NULL

	INVOKE WinMain,	NULL,
					NULL,
					NULL,
					NULL
	RET
Init ENDP

END Init