INCLUDE AdapterDef.inc
INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE CheckMacros.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

EXTERN CheckAdapter:PROTO
EXTERN GetSquareContentMv:PROTO
EXTERN GetSquareContentCheck:PROTO
EXTERN MoveProc:PROTO

EXTERN checkBoard:BOARDSTRUCT
EXTERN moveBoard:BOARDSTRUCT
EXTERN checkPass:CHECKMSG
EXTERN moveRet:MOVEMSG

PUBLIC PawnCheck
PUBLIC PawnMove

.code
; @ Desc:		Determines if a pawn move is valid
PawnMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
;				BYTE:	ah		-	true if forward 2 move and valid move, else false
	LOCAL pawnMv:MOVEMSG, ptrPawnMv:DWORD, pMvDiff:BOARDCOORD
	copyLocal SIZEOF MOVEMSG, eax, pawnMv
	MOV ptrPawnMv, eax

	mathAbsDiff pawnMv.curCoord.x, pawnMv.prevCoord.x
	MOV pMvDiff.x, al
	mathAbsDiff pawnMv.curCoord.y, pawnMv.prevCoord.y
	MOV pMvDiff.y, al

	CMP pMvDiff.y, 1			; If move goes further than forward, check if forward 2 is valid
	JNZ fwd2					;
	MOV al, pawnMv.prevCoord.y
	jmpIfBlack pawnMv.prevPc, blackFwd1
		CMP al, pawnMv.curCoord.y	; If moving in negative y direction (backwards), invalid
		JNB invalid					;
		JMP	fwd1					; valid fwd1 move
	blackFwd1:						
		CMP al, pawnMv.curCoord.y	; If moving in positive y direction (backwards), invalid
		JNA invalid					;
	fwd1:
		CMP pMvDiff.x, NULL		; If move goes outside of column of prev, check for capture
		JNZ capture				;
		CMP pawnMv.curPc, NULL	; If dest square not empty, invalid
		JNZ invalid				;
		JMP valid				; valid fwd1 move

	fwd2:
		CMP pMvDiff.y, 2		; If not fwd2, then invalid
		JNZ invalid				;
		CMP pMvDiff.x, NULL		; If move goes outside of column of prev, invalid
		JNZ invalid				;
		CMP pawnMv.curPc, NULL	; If dest square not empty, invalid
		JNZ invalid				;
		jmpIfBlack pawnMv.prevPc, blackFwd2
			CMP pawnMv.prevCoord.y, 2	; If not on 2nd rank, then invalid
			JNZ invalid					;
			MOV ax, pawnMv.prevCoord	; Use curCoord to check if piece is in between prev and cur coords
			JMP pathClear
		blackFwd2:
			CMP pawnMv.prevCoord.y, 7	; If not on 7th rank, then invalid
			JNZ invalid					;
			MOV ax, pawnMv.curCoord		; Use prevCoord to check if piece is in between prev and cur coords
		pathClear:
			INC ah						; Check coord above the one placed in ax
			CALL GetSquareContentMv
			CMP al, NULL				; If square not empty, invalid
			JNZ invalid					;
			MOV ah, TRUE
			JMP validFwd2

	capture:
		CMP pMvDiff.x, 1			; If moves further than 1 file, invalid
		JNZ invalid					;
		CMP pawnMv.curPc, NULL		; If dest square is empty, check for enPassant
		JZ enPassant				;
		JMP valid
	
	enPassant:
		MOV pawnMv.uMsg, MP_TRACKEDMOVE					; Send request for fwd2 tracked info
		MOV eax, ptrPawnMv								;
		CALL MoveProc									;
		allocLocalStruct MOVEMSG						; Create local MOVEMSG for fwd2 tracked info
		MOV esi, eax
		copyStruct SIZEOF MOVEMSG, OFFSET moveRet, esi	; Copy fwd2 tracked info into local variable
		
		CMP (MOVEMSG PTR [esi]).uMsg, FALSE				; If last was not fwd2, invalid
		JZ enPassantInvalid								;
		
		MOV al, (MOVEMSG PTR [esi]).curPc	; If fwd 2 pawn is not opposite color pawn of moving pawn,
		charToggle al						;	then invalid
		CMP al, pawnMv.prevPc				;
		JNZ enPassantInvalid				;

		MOV ax, (MOVEMSG PTR [esi]).curCoord	; Get coord of fwd2 move
		CMP ah, pawnMv.prevCoord.y				; If prevCoord rank not same as fwd2 move, then invalid
		JNZ enPassantInvalid					;
		CMP al, pawnMv.curCoord.x				; If not moving into file of fwd2 move, then invalid
		JNZ enPassantInvalid					;
		mathAbsDiff al, pawnMv.prevCoord.x		; If prevMove and fwd2 not in adjacent files, then invalid
		CMP al, 1								;
		JNZ enPassantInvalid					;

		MOV (MOVEMSG PTR [esi]).uMsg, MP_ENPASSANT
		MOV ax, (MOVEMSG PTR [esi]).curCoord
		MOV eax, esi
		CALL MoveProc
		deallocLocalStruct MOVEMSG				; deallocate struct
		JMP valid

	valid:
		MOV ah, FALSE		; Not fwd2 move
	validFwd2:
		MOV al, TRUE
		JMP done

	enPassantInvalid:
		deallocLocalStruct MOVEMSG				; deallocate local struct
	invalid:
		MOV al, FALSE 

	done:
	RET
PawnMove ENDP

; @ Desc:		Checks if a pawn move resulted in check
PawnCheck PROC
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG
; @ Return:		BYTE:	al		-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, kPos:BOARDCOORD, kPc:BYTE, pPc:BYTE
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	PUSH ecx

	MOV al, cMsg.pc
	MOV kPc, al
	getOpColorKingCoord kPc, ptrCMsg
	MOV kPos, ax

	getPawnMovesCapt cMsg.curCoord, cMsg.pc, pMoves
	PUSH eax
	MOVZX ecx, al
	DEC ecx			; Decrement for index

	testPawnCheck:
		testCheck pMoves[ecx * TYPE BOARDCOORD], kPc
		TEST al, TRUE
		JNZ done
		DEC ecx
		CMP ecx, NULL	; Loop until negative
		JNL testPawnCheck	;

	jmpIfBlack kPc, blackKing
		MOV bl, 1		; Check rank above if white king
		JMP testPCheck
	blackKing:
		MOV bl, -1		; Check rank below if black king
	
	testPCheck:
		ADD ah, bl
		DEC al				; Check left
		testCheck ax, cMsg.pc
		TEST al, TRUE
		JNZ done

		MOV ax, kPos
		ADD ah, bl
		INC al
		testCheck ax, cMsg.pc
		JMP done

	done:
	POP ecx					; deallocate pMoves from stack
	deallocMoves cl, ch		;
	POP ecx					; Restore ecx
	RET
PawnCheck ENDP
END