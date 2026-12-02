INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE AdapterDef.inc
INCLUDE CheckMacros.inc
INCLUDE CheckStructs.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC BishopCheck
PUBLIC BishopMove

EXTERN CheckAdapter:PROTO
EXTERN GetSquareContentCheck:PROTO
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN checkPass:CHECKMSG
EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG

.code
; @ Desc:		Determines if a bishop move is valid
BishopMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL bishopMv:MOVEMSG, ptrBishopMv:DWORD, bMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, bishopMv
	MOV ptrBishopMv, eax
	PUSHM < edx, ecx, ebx >

	mathDiff bishopMv.curCoord.x, bishopMv.prevCoord.x
	MOV bMvDiff.x, al
	mathDiff bishopMv.curCoord.y, bishopMv.prevCoord.y
	MOV bMvDiff.y, al

	MOV dx, bMvDiff
	getBInc bMvDiff
	CMP bMvDiff, NULL	; If diff of abs vals of x diff and y diff not equal, invalid
	JZ invalid			;

	MOVZX ebx, bMvDiff	; Increment to use
	mathAbs dl			; Make diff positive
	MOVZX ecx, dl		; Diff in movement from getRInc
	MOVZX edx, bishopMv.prevCoord

	startBishopLoop:
		LOOP bishopLoop
		JMP bishopDest
	bishopLoop:
		mathAddCoords dx, bx
		MOV dx, ax
		isValidDest dx, <GetSquareContentMv>,\
					<>, <>,\
					<isEmptySqr>, invalid
	JMP startBishopLoop

	bishopDest:
		isValidDest bishopMv.curCoord, <>,\
					bishopMv.prevPc, bishopMv.curPc,\
					<isDiffColor>, invalid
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
BishopMove ENDP

; @ Desc:		Checks if a bishop move resulted in check from the moving bishop
BishopCheck PROC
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
	getBInc ax
	CMP ax, FALSE
	JZ notCheck

	getBishopMovesDirected cMsg.curCoord, ax, bMoves
	PUSH eax
	MOV eax, dword ptr bMoves
	MOV eax, dword ptr bMoves + 4
	POP eax
	PUSHM < ebx, eax >
	testCheckWithBlock bMoves, al, kPc, GetSquareContentCheck

	MOV ebx, eax			; Save result before deallocMoves
	POP eax					; deallocate pMoves from stack
	deallocMoves al, ah		;
	MOV eax, ebx			; Restore result
	POP ebx					; Restore ecx

	notCheck:
	RET
BishopCheck ENDP

END