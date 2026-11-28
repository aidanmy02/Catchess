INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE Macros.inc

PUBLIC CheckProc

.data
checkBoard		BOARDSTRUCT		<>		; Mirrors the board in BoardProc

;checkRet		CHECKMSG		<>		; For passing infor back to check checking procedures

.code
CheckProc PROC

	RET
CheckProc ENDP
END