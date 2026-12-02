INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
INCLUDE ChessMacros.inc
INCLUDE CheckMacros.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc

PUBLIC GetSquareContentCheck
PUBLIC CheckCheck
PUBLIC CheckDiscovery
PUBLIC GetKingPos
PUBLIC SendCheck
PUBLIC UpdateKingPos

PUBLIC checkBoard

EXTERN BishopCheck:PROTO
EXTERN KnightCheck:PROTO
EXTERN RookCheck:PROTO
EXTERN PawnCheck:PROTO
EXTERN QueenCheck:PROTO

EXTERN BoardAdapter:PROTO
EXTERN CheckAdapter:PROTO
EXTERN GetSqrContent:PROTO

EXTERN checkPass:CHECKMSG

.data
checkBoard	BOARDSTRUCT		<>

wKingPos	BOARDCOORD		<5,1>	; Initial pos for white king
bKingPos	BOARDCOORD		<5,8>	; Initial pos for black king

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
		LEA eax, cMsg
		CALL BishopCheck
	JMP done
	kCheck:
	nCheck:
		LEA eax, cMsg
		CALL KnightCheck
	JMP done
	pCheck:
		LEA eax, cMsg
		CALL PawnCheck
	JMP done
	rCheck:
		LEA eax, cMsg
		CALL RookCheck
	JMP done
	qCheck:
		LEA eax, cMsg
		CALL QueenCheck
	JMP done

	done:
	RET
CheckCheck ENDP

; @ Desc:		Checks if a move causes a discovered check
CheckDiscovery PROC
; @ Params:		DWORD:	eax	-	ptr to a CHECKMSG containing WKING or BKING
; @				
; @ Return:		BYTE:	al	-	TRUE if discovered check, else FALSE
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, kPos:BOARDCOORD
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax
	PUSHM < edx, ecx, ebx >

	MOV cMsg.uMsg, CP_KINGPOS
	copyStruct SIZEOF CHECKMSG, ptrCMsg, OFFSET checkPass
	MOV al, ADAPT_CHECKMSG
	CALL CheckAdapter
	MOV kPos, ax

	mathAbsDiff cMsg.prevCoord.x, kPos.x
	MOV bl, al
	mathAbsDiff cMsg.prevCoord.y, kPos.y
	MOV bh, al
	MOV dx, cMsg.prevCoord
	SUB dl, kPos.x
	SUB dh, kPos.y
	MOV ax, dx
	GetRInc ax
	CMP ax, FALSE			; If not on a rook path, check bishop/queen discovery
	JZ bqCheckDiscovery		;
		CMP al, NULL			; If piece started in same file as king, check if it moved out of file
		JZ vertDiscovery		;
			MOV al, cMsg.prevCoord.y
			CMP al, cMsg.curCoord.y
			JZ done				; If didn't move off rank, no discovery
			JMP getCheckStatus
		vertDiscovery:
			MOV al, cMsg.prevCoord.x
			CMP al, cMsg.curCoord.x
			JZ done				; If didn't move off file, no discovery
			JMP getCheckStatus
	MOV bx, ax
	MOV dx, cMsg.curCoord
	SUB dl, kPos.x
	SUB dh, kPos.y
	MOV ax, dx
	CMP ax, FALSE
	JZ rqDiscovery
	rqDiscovery:
	bqCheckDiscovery:
	getCheckStatus:
	done:
	POPM < ebx, ecx, edx >
	RET
CheckDiscovery ENDP

; @ Desc:		Gets the specified king's position
GetKingPos PROC
; @ Params:		BYTE:	al	-	WKING or BKING
; @ Return:		WORD:	ax	-	corresponding king pos
	jmpIfBlack al, blackKing
		MOV ax, wKingPos
		JMP done
	blackKing:
		MOV ax, bKingPos

	done:
	RET
GetKingPos ENDP

; @ Desc:		Gets the content of a square specified by a board coord from checkBoard
GetSquareContentCheck PROC
; @ Params:		WORD:	ax		-	a board coord
; @ Return:		BYTE:	al		-	a piece code
	PUSH OFFSET checkBoard
	CALL GetSqrContent
	RET
GetSquareContentCheck ENDP

; @ Desc:		Sends message to BoardProc that king is in check
SendCheck PROC
; @ Params:		BYTE:	al	-	piece code
; @ Return:		VOID
	LOCAL cMsg:CHECKMSG
	MOV cMsg.uMsg, BP_CHECK
	getOpColorKing al
	MOV cMsg.pc, al
	CALL GetKingPos
	MOV cMsg.curCoord, ax
	LEA eax, cMsg
	copyStruct SIZEOF CHECKMSG, eax, OFFSET checkPass
	MOV al, ADAPT_CHECKMSG
	CALL BoardAdapter
	RET
SendCheck ENDP

; @ Desc:		Updates a king's position after a king move
UpdateKingPos PROC
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG
; @ Returns:	VOID
	PUSHM < edi, esi >
	MOV esi, eax

	MOV al, (CHECKMSG PTR [esi]).pc
	jmpIfBlack al, blackKing
		LEA edi, wKingPos
		JMP setNewPos
	blackKing:
		LEA edi, bKingPos
	setNewPos:
		MOV ax, (CHECKMSG PTR [esi]).curCoord
		MOV (BOARDCOORD PTR [edi]), ax

	POPM < esi, edi >
	RET
UpdateKingPos ENDP

END