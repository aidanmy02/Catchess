INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
EXTERN OldMoveProc:PROTO

PUBLIC MoveProc
.data

.code
; @ Desc:		Entry point for all move related operations and calls
MoveProc PROC
; @ Params:		DWORD: eax		-	ptr to a MOVEMSG struct
; @ Return:		VOID
	CALL OldMoveProc
	RET
MoveProc ENDP

END