INCLUDE Chess.inc
INCLUDE Config.inc

PUBLIC Init

EXTERN InitWnd:PROTO

.code
Init PROC
	CALL InitWnd
	INVOKE WinMain,	NULL,
					NULL,
					NULL,
					NULL
	RET
Init ENDP

END Init