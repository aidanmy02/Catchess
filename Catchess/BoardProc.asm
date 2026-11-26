INCLUDE Config.inc
INCLUDE Board.inc
INCLUDE BoardDef.inc
INCLUDE BoardStructs.inc

; Procedures
PUBLIC BoardProc

PUBLIC boardPass

EXTERN OldBoardProc:PROTO
EXTERN GetSqrContent:PROTO
.data
; BOARDMSG structs
boardPass BOARDMSG <>

.code
; @ Desc:		Entry point for board related operations and calls
BoardProc PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG struct
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp
	MOV eax, [ebp + 8]
	PUSH esi
	MOV esi, eax
	CMP esi, BP_MOVE
	JZ move
	move:
		MOVZX eax, (BOARDMSG PTR [esi]).coord
		CALL GetSqrContent
		MOV (BOARDMSG PTR [esi]).pc, al
		JMP done
	done:
	PUSH eax
	CALL OldBoardProc
	POP ebp
	POP esi
	RET
BoardProc ENDP

END