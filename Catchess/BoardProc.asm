INCLUDE Config.inc
INCLUDE Board.inc
INCLUDE BoardDef.inc
INCLUDE BoardStructs.inc

; Procedures
PUBLIC BoardProc

PUBLIC boardPass

EXTERN OldBoardProc:PROTO
.data
; BOARDMSG structs
boardPass BOARDMSG <>

.code
BoardProc PROC
	PUSH ebp
	MOV ebp, esp
	MOV eax, [ebp + 8]
	PUSH eax
	CALL OldBoardProc
	POP ebp
	RET
BoardProc ENDP

END