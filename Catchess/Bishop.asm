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
; @ Params:		PTR:	[ebp + 8]	-	ptr to a MOVEMSG
; @ Return:		BYTE:	al			-	true if valid move, else false
	PUSH ebp
	MOV ebp, esp
	mMsg EQU (MOVEMSG PTR [ebp + 8]			; Get ptr to MOVEMSG param
	ptrMMsg EQU DWORD PTR [ebp + 8]

	SUB esp, SIZEOF BOARDCOORD + TYPE DWORD	; Create local board coord
	dealloc EQU DWORD PTR [ebp - 4]			;
	MOV dealloc
	diff EQU (BOARDCOORD PTR [ebp - 6])		; 

	copyStruct MOVEMSG, [eax], mMsg
	PUSHM < edx, ecx, ebx >

	mathDiff mMsg.curCoord.x, mMsg.prevCoord.x
	MOV diff.x, al
	mathDiff mMsg.curCoord.y, mMsg.prevCoord.y
	MOV diff.y, al

	MOV dx, diff
	getBInc diff
	CMP diff, NULL	; If diff of abs vals of x diff and y diff not equal, invalid
	JZ invalid			;

	MOVZX ebx, diff	; Increment to use
	mathAbs dl			; Make diff positive
	MOVZX ecx, dl		; Diff in movement from getRInc
	MOVZX edx, mMsg.prevCoord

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
		isValidDest mMsg.curCoord, <>,\
					mMsg.prevPc, mMsg.curPc,\
					<isDiffColor>, invalid
		JMP valid

	valid:
		MOV al, TRUE
		JMP done

	invalid:
		MOV al, FALSE
		JMP done

	done:
	POPM < ebx, ecx, edx, ebp >
	RET
BishopMove ENDP

; @ Desc:		Checks if a bishop move resulted in check from the moving bishop
BishopCheck PROC
; @ Params:		PTR:	[ebp + 8]	-	ptr to a CHECKMSG
; @ Return:		BYTE:	al			-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, kPos:BOARDCOORD, kPc:BYTE
	
	PUSH ebp
	MOV ebp, esp
	cMsg EQU (CHECKMSG PTR [ebp + 8]	; Get ptr to CHECKMSG param
	ptrCMsg EQU DWORD PTR [ebp + 8]

	SUB esp, 6

	copyStruct CHECKMSG, [eax], cMsg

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

	PUSH ebx
	getBishopMovesDirected cMsg.curCoord, ax, bMoves
	PUSH eax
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