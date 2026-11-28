INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc

PUBLIC CheckProc

PUBLIC checkPass

.data
checkBoard		BOARDSTRUCT		<>		; Mirrors the board in BoardProc

checkPass		CHECKMSG		<>		; For passing info to CheckAdapter
checkRet		CHECKMSG		<>		; For passing info back to check checking procedures

.code
CheckProc PROC

	RET
CheckProc ENDP
END