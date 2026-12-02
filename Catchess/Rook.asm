INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE	AdapterDef.inc
INCLUDE CheckMacros.inc
INCLUDE CheckStructs.inc
INCLUDE BoardDef.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC RookCheck
PUBLIC RookMove

EXTERN CheckAdapter:PROTO
EXTERN GetSquareContentCheck:PROTO
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN checkPass:CHECKMSG
EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG

.code
; @ Desc:		Determines if a rook move is valid
RookMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL rookMv:MOVEMSG, ptrRookMv:DWORD, rMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, rookMv
	MOV ptrRookMv, eax

	PUSHM < edx, ecx, ebx >

	mathDiff rookMv.curCoord.x, rookMv.prevCoord.x
	MOV rMvDiff.x, al
	mathDiff rookMv.curCoord.y, rookMv.prevCoord.y
	MOV rMvDiff.y, al

	getRInc rMvDiff
	CMP rMvDiff, NULL
	JZ invalid

	MOVZX ebx, rMvDiff	; Increment to use
	mathAbs al			; Make diff positive
	MOVZX ecx, al		; Diff in movement from getRInc
	MOVZX edx, rookMv.prevCoord

	startRookLoop:
		LOOP rookLoop
		JMP rookDest
	rookLoop:
		mathAddCoords dx, bx
		MOV dx, ax
		isValidDest dx, <GetSquareContentMv>,\
					<>, <>,\
					<isEmptySqr>, invalid
	JMP startRookLoop

	rookDest:
		isValidDest rookMv.curCoord, <>,\
					rookMv.prevPc, rookMv.curPc,\
					<isDiffColor>, invalid
		MOV eax, ptrRookMv
		CALL SetRookTargetMove
		JMP valid

	valid:
		MOV al, TRUE
		JMP done

	invalid:
		MOV al, FALSE
		JMP done

	done:
	POPM < ebx, ecx, edx >
	RET
RookMove ENDP

; @ Desc:		Checks if a rook move resulted in check
RookCheck PROC
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG
; @ Return:		BYTE:	al		-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, kPos:BOARDCOORD, kPc:BYTE
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	MOV kPc, WKING					; Get the opposite color king
	getOpColorPiece cMsg.pc, kPc	;

	MOV checkPass.uMsg, CP_KINGPOS	; Get king position
	MOV al, kPc						;
	MOV checkPass.pc, al			;
	MOV al, ADAPT_CHECKMSG			;
	CALL CheckAdapter				;
	MOV kPos, ax

	SUB al, cMsg.curCoord.x		; Get diff with kPos as dest
	SUB ah, cMsg.curCoord.y		; 
	getRInc ax
	CMP ax, FALSE
	JZ notCheck
	
	getRookMovesDirected cMsg.curCoord, ax, rMoves
	PUSHM < ebx, eax >
	testCheckWithBlock rMoves, al, kPc, GetSquareContentCheck

	MOV ebx, eax			; Save result before deallocMoves
	POP eax					; deallocate pMoves from stack
	deallocMoves al, ah		;
	MOV eax, ebx			; Restore result
	POP ebx					; Restore ecx

	notCheck:
	RET
RookCheck ENDP

; @ Desc:		Sets the value of ah to target code for rook move if relevant
SetRookTargetMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	ah		-	target move code
	PUSH esi
	MOV esi, eax
	MOV ax, (MOVEMSG PTR [esi]).prevCoord

	jmpIfBlack (MOVEMSG PTR [esi]).prevPc, blackRook 
		CMP ah, 1			; If white and not first rank, already moved
		JNZ notTargeted		;
		CMP al, 1			; If white and first rank and a file, white queenside rook move
		JZ qsRook			;
		CMP al, NUM_COLS	; If white and first rank and h file, white kingside rook move
		JZ ksRook
		JMP notTargeted		; already moved
	blackRook:
		CMP ah, NUM_ROWS	; If black and not eighth rank, already moved
		JNZ notTargeted		;
		CMP al, 1			; If black and eighth rank and a file, black queenside rook move
		JZ qsRook			;
		CMP al, NUM_COLS	; If black and eighth rank and h file, black kingside rook move
		JZ ksRook			;
		JMP notTargeted		; already moved

	qsRook:
		MOV ah, TM_QSROOK
		JMP done

	ksRook:
		MOV ah, TM_KSROOK
		JMP done

	notTargeted:
		MOV ah, NULL

	done:
	POP esi
	RET
SetRookTargetMove ENDP

END