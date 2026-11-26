INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE MoveStructs.inc
EXTERN OldMoveProc:PROTO

PUBLIC MoveProc

EXTERN MoveCheck:PROTO
.data

.code
; @ Desc:		Entry point for all move related operations and calls
MoveProc PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG struct
; @ Return:		BYTE:	al		-	TRUE if move is valid, else FALSE
	LOCAL mvMsg:MOVESTRUCT, ptrMvMsg:DWORD
	PUSH edi
	PUSH esi
	MOV esi, eax
	LEA edi, mvMsg
	copyStruct SIZEOF MOVEMSG, esi, edi
	MOV ptrMvMsg, edi
	CMP mvMsg.uMsg, MP_MOVE
	JZ mv

	mv:
		MOV eax, ptrMvMsg
		CALL MoveCheck
		MOV al, FALSE
		JMP done

	done:
	POP esi
	POP edi
	RET
MoveProc ENDP

END