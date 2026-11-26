INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE AdapterMacros.inc
INCLUDE BoardDef.inc
INCLUDE BoardStructs.inc
INCLUDE MoveStructs.inc

.code
; @ Desc:		Access point for other modules to move related operations and calls
MoveAdapter PROC
; @ Params:		BYTE:	al		-	Code for the type of struct to be converted
; @ Return:		VOID

	RET
MoveAdapter ENDP
END