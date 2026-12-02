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

	mathDiff bishopMv.curCoord.x, bishopMv.prevCoord.x
	MOV bMvDiff.x, al
	mathDiff bishopMv.curCoord.y, bishopMv.prevCoord.y
	MOV bMvDiff.y, al

	getBInc bMvDiff
	CMP bMvDiff, NULL	; If diff of abs vals of x diff and y diff not equal, invalid
	JZ invalid			;

	MOVZX ebx, bMvDiff	; Increment to use
	mathAbs al			; Make diff positive
	MOVZX ecx, al		; Diff in movement from getRInc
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

	PUSHM < edx, ecx, ebx >

	done:
	POPM < ebx, ecx, edx >
	RET
BishopMove ENDP

; @ Desc:		Checks if a bishop move resulted in check from the moving bishop
BishopCheck PROC

	RET
BishopCheck ENDP

END