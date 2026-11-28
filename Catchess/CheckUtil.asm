INCLUDE Config.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
INCLUDE ChessMacros.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc

;PUBLIC GetSquareContentCheck
PUBLIC CheckCheck

EXTERN GetSqrContent:PROTO

;EXTERN checkBoard:BOARDSTRUCT

.code
; @ Desc:		Calls the check checking procedure for a piece
CheckCheck PROC
	RET
CheckCheck ENDP
END