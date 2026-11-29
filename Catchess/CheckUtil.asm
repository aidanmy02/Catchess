INCLUDE Config.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
INCLUDE ChessMacros.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc

;PUBLIC GetSquareContentCheck
PUBLIC CheckCheck
PUBLIC UpdateKingPos

PUBLIC checkBoard
EXTERN GetSqrContent:PROTO

.data
checkBoard	BOARDSTRUCT		<>

.code
; @ Desc:		Calls the check checking procedure for a piece
CheckCheck PROC
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG struct
; @ Return:		BYTE:	al		-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	MOV al, cMsg.pc		; Set to lower case for switch cases below
	charToLower al		;

	CMP al, 'b'
	JZ bCheck
	CMP al, 'n'
	JZ nCheck
	CMP al, 'p'
	JZ pCheck
	CMP al, 'r'
	JZ rCheck
	CMP al, 'q'
	JZ qCheck
	CMP al, 'k'
	JZ kCheck
	MOV al, FALSE
	JMP done

	bCheck:
	kCheck:
	nCheck:
	pCheck:
	rCheck:
	qCheck:

	done:
	RET
CheckCheck ENDP

UpdateKingPos PROC
	RET
UpdateKingPos ENDP

END