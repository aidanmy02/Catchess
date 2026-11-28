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
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG struct
; @ Return:		BYTE:	al		-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	bCheck:
	kCheck:
	nCheck:
	pCheck:
	rCheck:
	qCheck:

	POP ebp
	RET
CheckCheck ENDP

END