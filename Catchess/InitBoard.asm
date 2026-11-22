INCLUDE Config.inc
INCLUDE Chess.inc

INFINITE EQU 0FFFFFFFFh

; Source: https://learn.microsoft.com/en-us/windows/win32/api/synchapi/nf-synchapi-signalobjectandwait
;		  https://learn.microsoft.com/en-us/windows/win32/sync/wait-functions
WaitForSingleObject PROTO,	hHandle:DWORD,
							dwMilliseconds:DWORD

END