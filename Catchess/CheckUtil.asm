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
	JMP done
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

; @ Desc:		Initializes CHECKMSG and calls Discovery
CheckDiscovery PROC
; @ Params:		DWORD:	eax	-	ptr to a CHECKMSG
; @ Return:		BYTE:	al	-	TRUE if discovered check, else FALSE
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, kPos:BOARDCOORD
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	MOV al, WKING
	getOpColorPiece cMsg.pc, al
	MOV cMsg.Pc, al
	LEA eax, cMsg
	CALL Discovery
	RET
CheckDiscovery ENDP

; @ Desc:		Checks if a move causes a discovered check
Discovery PROC
; @ Params:		DWORD:	eax	-	ptr to a CHECKMSG containing WKING or BKING
; @				
; @ Return:		BYTE:	al	-	TRUE if discovered check, else FALSE
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, kPos:BOARDCOORD
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax
	PUSH ebx

	MOV cMsg.uMsg, CP_KINGPOS
	copyStruct SIZEOF CHECKMSG, ptrCMsg, OFFSET checkPass
	MOV al, ADAPT_CHECKMSG
	CALL CheckAdapter
	MOV kPos, ax

	MOV bx, cMsg.prevCoord
	SUB bl, kPos.x
	SUB bh, kPos.y
	MOV ax, bx
	GetRInc ax
	CMP ax, FALSE			; If not on a rook path, check bishop/queen discovery
	JZ bqDiscovery			;
		MOV bx, ax
		CMP al, NULL			; If piece started in same file as king, check if it moved out of file
		JZ vertDiscovery		;
			MOV al, cMsg.prevCoord.y
			CMP al, cMsg.curCoord.y
			JZ isNotCheck		; If didn't move off rank, no discovery
			JMP rqDiscovery
		vertDiscovery:
			MOV al, cMsg.prevCoord.x
			CMP al, cMsg.curCoord.x
			JZ isNotCheck		; If didn't move off file, no discovery
			JMP rqDiscovery
	
	rqDiscovery:
		PUSH ebx
		getRookMovesDirected kPos, bx, rMoves
		PUSH eax
		MOV bl, al
		MOV al, WROOK
		getOpColorPiece cMsg.pc, al
		testcheckWithBlock rMoves, bl, al, GetSquareContentCheck
		TEST al, TRUE
		JNZ dealloc
		POPUSH ebx
		MOV al, WQUEEN
		getOpColorPiece cMsg.pc, al
		testcheckWithBlock rMoves, bl, al, GetSquareContentCheck
	JMP dealloc

	bqDiscovery:
	MOV ax, bx
	GetBInc ax
	CMP ax, FALSE			; If not on a bishop path, then not discovery
	JZ isNotCheck			;
		MOV bx, ax
		MOV ax, cMsg.curCoord
		SUB al, kPos.x
		SUB ah, kPos.y
		GetBInc ax
		CMP ax, bx			; If same inc as prevCoord, then not discovery
		JZ isNotCheck

		PUSH ebx
		getBishopMovesDirected kPos, bx, bMoves
		PUSH eax
		MOV bl, al
		MOV al, WBISHOP
		getOpColorPiece cMsg.pc, al
		testcheckWithBlock bMoves, bl, al, GetSquareContentCheck
		TEST al, TRUE
		JNZ dealloc
		POPUSH ebx
		MOV al, WQUEEN
		getOpColorPiece cMsg.pc, al
		testcheckWithBlock bMoves, bl, al, GetSquareContentCheck
	JMP dealloc

	dealloc:
		MOV ebx, eax			; Save result before deallocMoves
		POP eax					; deallocate pMoves from stack
		deallocMoves al, ah		;
		MOV eax, ebx			; Restore result
		POP ebx					; Restore ebx
	JMP done

	isNotCheck:
		MOV al, FALSE

	done:
	POP ebx
	RET
Discovery ENDP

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