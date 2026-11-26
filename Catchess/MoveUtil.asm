INCLUDE Config.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE MoveStructs.inc

.code

; @ Desc:		Calls the move checking procedure for a piece
MoveCheck PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG struct
; @ Return:		BYTE:	al		-	TRUE if move is valid, else FALSE
	LOCAL mvCheck:MOVEMSG
	PUSH edi
	PUSH esi
	MOV esi, eax
	LEA edi, mvCheck
	copyStruct SIZEOF MOVEMSG, esi, edi

	POP esi
	POP edi
	RET
MoveCheck ENDP
END