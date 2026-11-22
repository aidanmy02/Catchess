INCLUDE Chess.inc
INCLUDE Config.inc

PUBLIC Init

.code
Init PROC
	INVOKE WinMain,	NULL,
					NULL,
					NULL,
					NULL
	RET
Init ENDP

END Init