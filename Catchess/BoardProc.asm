INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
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
bpMsg BOARDMSG <>

.code
; @ Desc:		Entry point for board related operations and calls
BoardProc PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG struct
; @ Return:		VOID
	PUSH esi
	MOV esi, eax
	CMP esi, BP_MOVE
	JZ move

	move:
		copyStruct SIZEOF BOARDMSG, esi, OFFSET bpMsg
		MOVZX eax, (BOARDMSG PTR [esi]).coord
		CALL GetSqrContent
		MOV (BOARDMSG PTR [esi]).pc, al
		copyStruct SIZEOF BOARDMSG, OFFSET bpMsg, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		JMP done

	done:
	POP esi
	RET
BoardProc ENDP

END