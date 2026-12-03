INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE AdapterDef.inc
INCLUDE AdapterMacros.inc
INCLUDE CheckMacros.inc
INCLUDE CheckStructs.inc
INCLUDE BoardDef.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC KingChecked
PUBLIC KingMove

EXTERN BoardAdapter:PROTO
EXTERN CheckAdapter:PROTO
EXTERN GetSquareContentCheck:PROTO
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO

EXTERN RookMove:PROTO

EXTERN checkPass:CHECKMSG
EXTERN movePass:MOVEMSG
EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG

.code
; @ Desc:		Determines if a king move is valid
KingMove PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG
; @ Return:		BYTE:	al		-	true if valid move, else false
	LOCAL kingMv:MOVEMSG, ptrKingMv:DWORD, kMvDiff:BOARDCOORD,
		  opColorKing:BOARDCOORD, castleMv:MOVEMSG, castleInfo:CASTLESTRUCT
	copyLocal SIZEOF MOVEMSG, eax, kingMv
	MOV ptrKingMv, eax

	PUSHM < edx, ecx, ebx >

	mathAbsDiff kingMv.curCoord.x, kingMv.prevCoord.x
	MOV kMvDiff.x, al
	mathAbsDiff kingMv.curCoord.y, kingMv.prevCoord.y
	MOV kMvDiff.y, al

	MOV ax, kMvDiff
	OR ax, 0101h		; Set bit 0 of x and y coords
	XOR ax, 0101h		; If any other bit than bit 0 is set, then invalid
	JNZ castle			;

	isValidDest kingMv.curCoord, <>,\
				kingMv.prevPc, kingMv.curPc,\
				<isDiffColor>, invalid
	MOV checkPass.uMsg, CP_KINGPOS
	MOV al, WKING
	getOpColorPiece kingMv.prevPc, al
	MOV checkPass.pc, al
	MOV al, ADAPT_CHECKMSG
	CALL CheckAdapter
	MOV opColorKing, ax
	mathAbsDiff kingMv.curCoord.x, opColorKing.x
	CMP al, 1
	JA notAdjacent
	mathAbsDiff kingMv.curCoord.y, opColorKing.y
	CMP al, 1
	JBE invalid
	notAdjacent:
	JMP valid

	castle:
		jmpIfBlack kingMv.prevPc, blackKing
			CMP kingMv.prevCoord.y, 1
			JNZ invalid
			CMP kingMv.curCoord.y, 1
			JNZ invalid
			JMP xCastle
		blackKing:
			CMP kingMv.prevCoord.y, 8
			JNZ invalid
			CMP kingMv.curCoord.y, 8
			JNZ invalid
		xCastle:
			CMP kingMv.prevCoord.x, 5
			JNZ invalid
			MOV castleMv.uMsg, BP_CHECKSTATUS
			LEA eax, castleMv
			copyStruct SIZEOF MOVEMSG, eax, OFFSET movePass
			MOV al, ADAPT_MOVEMSG
			CALL BoardAdapter
			TEST al, TRUE
			JNZ invalid
			copyStruct SIZEOF MOVEMSG, ptrKingMv, OFFSET checkPass
			MOV checkPass.uMsg, BP_TRACKEDMOVE
			MOV al, ADAPT_CHECKMSG
			CALL BoardAdapter
			CMP ax, NULL		;
			JNZ invalid			; If king has moved or in check, invalid
			MOV castleInfo, eax
			SHR eax, 16			; Get rook castle data
			TEST al, TRUE
			JNZ kingsideCastle
				CMP kingMv.curCoord.x, 3
				JNZ kingSideCastle
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, ptrKingMv, eax
				MOV castleMv.curCoord.x, 2
				LEA eax, castleMv
				CALL RookMove
				TEST al, TRUE
				JZ invalid
				MOV al, 2
				MOV ah, kingMv.prevCoord.y
				CALL GetSquareContentMv
				CMP al, NULL
				JNZ invalid
				MOV al, kingMv.prevPc
				MOV castleMv.curPc, al
				MOV castleMv.uMsg, BP_KINGCHECKED
				MOV castleMv.curCoord.x, 3
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, eax, OFFSET movePass
				MOV al, ADAPT_MOVEMSG
				CALL BoardAdapter
				TEST al, TRUE
				JNZ invalid
				MOV castleMv.curCoord.x, 4
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, eax, OFFSET movePass
				MOV al, ADAPT_MOVEMSG
				CALL BoardAdapter
				TEST al, TRUE
				JNZ invalid
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, eax, OFFSET movePass
				MOV movePass.uMsg, BP_CASTLE
				MOV movePass.prevCoord.x, 1
				MOV movePass.curCoord.x, 4 
				MOV al, WROOK
				getSameColorPiece castleMv.prevPc, al
				MOV movePass.curPc, al
				MOV movePass.prevPc, NULL
				MOV al, ADAPT_MOVEMSG
				CALL BoardAdapter
				MOV al, TRUE
				JMP done

			kingsideCastle:
				TEST castleInfo.hasMovedKSRook, TRUE	; If kingside rook has moved, invalid
				JNZ invalid								;
				CMP kingMv.curCoord.x, 7
				JNZ	invalid
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, ptrKingMv, eax
				MOV castleMv.curCoord.x, 7 
				LEA eax, castleMv
				CALL RookMove
				TEST al, TRUE
				JZ invalid
				MOV al, kingMv.curPc
				CMP al, NULL
				JNZ invalid
				MOV al, kingMv.prevPc
				MOV castleMv.curPc, al
				MOV castleMv.uMsg, BP_KINGCHECKED
				MOV castleMv.curCoord.x, 6
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, eax, OFFSET movePass
				MOV al, ADAPT_MOVEMSG
				CALL BoardAdapter
				TEST al, TRUE
				JNZ invalid
				MOV castleMv.curCoord.x, 7
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, eax, OFFSET movePass
				MOV al, ADAPT_MOVEMSG
				CALL BoardAdapter
				TEST al, TRUE
				JNZ invalid
				LEA eax, castleMv
				copyStruct SIZEOF MOVEMSG, eax, OFFSET movePass
				MOV movePass.uMsg, BP_CASTLE
				MOV movePass.prevCoord.x, 8
				MOV movePass.curCoord.x, 6
				MOV al, WROOK
				getSameColorPiece castleMv.prevPc, al
				MOV movePass.curPc, al
				MOV movePass.prevPc, NULL
				MOV al, ADAPT_MOVEMSG
				CALL BoardAdapter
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
KingMove ENDP

; Desc:		Checks if a king move resulted that king being in check
KingChecked PROC
; @ Params:		PTR:	eax		-	ptr to a CHECKMSG
; @ Return:		BYTE:	al		-	check code
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD, cPc:BYTE, qPc:BYTE
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	PUSHM < edi, ecx >
	SUB esp, TYPE WORD * 8
	MOV edi, esp
	incs EQU WORD PTR [edi]
	MOV incs,		FPOS
	MOV incs[2],	FNEG
	MOV incs[4],	BPOS
	MOV incs[6],	BNEG
	MOV incs[8],	HPOS
	MOV incs[10],	HNEG
	MOV incs[12],	VPOS
	MOV incs[14],	VNEG

	MOV cPc, WBISHOP
	getOpColorPiece cMsg.pc, cPc
	MOV qPc, WQUEEN
	getOpColorPiece cMsg.pc, qPc

	MOV ecx, 3
	XOR eax, eax
	PUSHM < ebx, eax >
	bqTestCheckLoop:
		POP ebx		; restore stale register (bh) and bc count (bl) to ebx
		getBishopMovesDirected cMsg.curCoord, incs, cMoves
		ADD bl, al	; Add updated stale register count
		ADD bh, ah	; Add updated num bcs pushed
		PUSHM < ebx, eax >	; Save total count and current count
		testCheckWithBlock cMoves, al, cPc, GetSquareContentCheck
		TEST al, TRUE
		JNZ donePop
		POP eax				; Restore current count of moves
		testCheckWithBlock cMoves, al, qPc, GetSquareContentCheck
		TEST al, TRUE
		JNZ done
		ADD edi, 2
		DEC ecx
	CMP ecx, NULL
	JNL bqTestCheckLoop

	MOV ecx, 3
	MOV cPc, WROOK
	getOpColorPiece cMsg.pc, cPc
	rqTestCheckLoop:
		POP ebx		; restore stale register (bh) and bc count (bl) to ebx
		getRookMovesDirected cMsg.curCoord, incs, cMoves
		ADD bl, al	; Add updated stale register count
		ADD bh, ah	; Add updated num bcs pushed
		PUSHM < ebx, eax >		; Save total count and current count
		testCheckWithBlock cMoves, al, cPc, GetSquareContentCheck
		TEST al, TRUE
		JNZ donePop
		POP eax					; Restore current count of moves
		testCheckWithBlock cMoves, al, qPc, GetSquareContentCheck
		TEST al, TRUE
		JNZ done
		ADD edi, 2
		DEC ecx
	CMP ecx, NULL
	JNL rqTestCheckLoop

	MOV cPc, WKNIGHT
	getOpColorPiece cMsg.pc, cPc
	POP ebx
	getKnightMoves cMsg.curCoord, cMoves
	ADD bl, al
	ADD bh, ah
	PUSH ebx
	testCheckNoBlock cMoves, al, cPc, GetSquareContentCheck
	TEST al, TRUE
	JNZ done
	CMP cMsg.uMsg, CP_BLOCK
	JZ done

	MOV cPc, WPAWN
	getSameColorPiece cMsg.pc, cPc		; Use same piece to get square attacking
	POP ebx									;	opposite color pawn could be in
	getPawnMovesCapt cMsg.curCoord, cPc, cMoves
	ADD bl, al
	ADD bh, ah
	PUSH ebx
	MOV cPc, WPAWN
	getOpColorPiece cMsg.pc, cPc
	testCheckNoBlock cMoves, al, cPc, GetSquareContentCheck
	JMP done				; Since pawn test last test, result is result of KingChecked

	donePop:
	POP ebx					; Discard leftover push
	done:
	MOV ebx, eax			; Save result before deallocMoves
	POP eax					; deallocate pMoves from stack
	deallocMoves al, ah		;
	MOV eax, ebx			; Restore result
	POP ebx					; Restore ebx
	ADD esp, TYPE WORD * 8	; Dealloc incs local var
	POPM < ecx, edi >
	RET
KingChecked ENDP
END