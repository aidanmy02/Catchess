INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE Macros.inc
INCLUDE Board.inc
INCLUDE BoardMacros.inc
INCLUDE BoardStructs.inc
INCLUDE BoardDef.inc
INCLUDE AdapterDef.inc

PUBLIC board
PUBLIC curHL
PUBLIC prevHL
PUBLIC isWhiteMove
PUBLIC CheckStatus
PUBLIC GetSqrContent
PUBLIC SetMove
PUBLIC SetSqrContent
PUBLIC SetTrackedMove
PUBLIC isWhitePiece
PUBLIC OldBoardProc
PUBLIC GetCheck
PUBLIC GetCheckmate
PUBLIC GetMove
PUBLIC TrackedMoveHandler
PUBLIC UpdateTrackedMove

EXTERN boardPass:BOARDMSG

EXTERN WndAdapter:PROTO
EXTERN CheckAdapter:PROTO
EXTERN MoveProc:PROTO
EXTERN MoveAdapter:PROTO

EXTERN checkBoard:BOARDSTRUCT
EXTERN moveBoard:BOARDSTRUCT

numCols EQU 8
numRows EQU 8

.data
; Initialize board
board BOARDSTRUCT <>

; For initialization
move MOVESTRUCT <>
curHL MOVESTRUCT <>
prevHL MOVESTRUCT <,<NULL,NULL>,,>

isWhiteMove BYTE		TRUE		; BOOL: Game starts with white move
isCheck		BYTE		FALSE
lastFwd2	BOARDMSG	<FALSE>		; If last move was fwd2, uMsg is TRUE 

wCastle		CASTLESTRUCT	<>
bCastle		CASTLESTRUCT	<>
.code
OldBoardProc PROC
	PUSH ebp
	MOV ebp, esp
	MOV esi, [ebp + 8]		; MOVESTRUCT
	MOV eax, (MOVESTRUCT PTR [esi]).uMsg
	CMP eax, BP_CONT
	JZ bpCont
	CMP eax, BP_COLOR
	JZ bpColor
	CMP eax, BP_MOVE
	JZ bpMove
	CMP eax, BP_INIT
	JZ bpInit
	CMP eax, BP_ENPASSANT
	JZ bpEnPassant
	CMP eax, BP_CASTLE
	JZ bpCastle
	CMP eax, BP_CHECK
	JZ bpCheck
	CMP eax, BP_TESTCHECK
	JZ bpTestCheck
	CMP eax, BP_TESTMATE
	JZ bpTestMate
	JMP bpDone

	bpInit:
		;CALL InitBoard
		INVOKE ExitThread,	NULL

	bpCont:
		MOV eax, (MOVESTRUCT PTR [esi]).coord
		CALL getSqrContent
		MOV (MOVESTRUCT PTR [esi]).piece, al
		JMP bpDone

	bpColor:
		MOV eax, (MOVESTRUCT PTR [esi]).coord
		CALL getSqrColor
		MOV (MOVESTRUCT PTR [esi]).sqrColor, al
		JMP bpDone

	bpMove:
		MOVZX eax, prevHL.piece
		CALL isWhitePiece
		CMP al, isWhiteMove
		JNZ bpDone

		CALL isValidMove
		CMP al, FALSE		; Exit if not valid move
		JZ bpDone

		; Move prevHL.piece into curHL.piece
		MOVZX eax, prevHL.piece
		MOV curHL.piece, al
		MOV prevHL.piece, NULL

		; Update window
		INVOKE SendMessageA,	hWndMain,\			; hWnd
								WM_SQR,\			; uMsg
								ADDR prevHL,\		; wParam
								NULL				; lParam
		
		; Next player's move
		XOR isWhiteMove, TRUE
		MOV eax, MP_CHECK
		CALL MoveProc
		JMP bpDone

	bpEnPassant:
		; MoveProc sets square piece to NULL
		PUSH NULL
		MOV eax, (MOVESTRUCT PTR [esi]).coord
		CALL SetSqrContent
		INVOKE SendMessageA,	hWndMain,\
								WM_SQR,\
								esi,\
								NULL
		JMP bpDone

	bpCastle:
		; MoveProc calls once for rook, king is handled in return to case BP_MOVE
		PUSH NULL
		MOV eax, prevHL.coord
		CALL SetSqrContent

		MOVZX eax, curHL.piece
		PUSH eax
		MOV eax, curHL.coord
		CALL SetSqrContent
		INVOKE SendMessageA,	hWndMain,\
								WM_SQR,\
								ADDR prevHL,\
								NULL
		INVOKE SendMessageA,	hWndMain,\
								WM_SQR,\
								ADDR curHL,\
								NULL
		JMP bpDone

	bpCheck:
		INVOKE SendMessageA,	hWndMain,\
								WM_SQR,\
								esi,\
								NULL
		JMP bpDone
	
	; Tests if king is still in check in new position
	bpTestCheck:
		PUSH NULL
		MOV eax, prevHL.coord
		CALL SetSqrContent

		MOVZX eax, prevHL.piece
		PUSH eax
		MOV eax, curHL.coord
		CALL SetSqrContent

		MOV eax, MP_TESTCHECK
		CALL MoveProc
		TEST al, TRUE			; If not check, then keep current position in board
		JZ bpDone

		PUSH eax
		MOVZX eax, curHL.piece
		PUSH eax
		MOV eax, curHL.coord
		CALL SetSqrContent

		MOVZX eax, prevHL.piece
		PUSH eax
		MOV eax, prevHL.coord
		CALL SetSqrContent
		POP eax
		JMP bpDone

	bpTestMate:
		MOVZX eax, curHL.piece
		CALL isWhitePiece			; Get placeholder piece for king
		CMP al, TRUE				;
		JZ whitePiece				;
		CMP eax, 'n'				;
		JNZ useWPawn				;
		MOV eax, 'P'				;
		JMP startSwap				;
		useWPawn:					;
		MOV eax, 'N'				;
		JMP startSwap				;
		whitePiece:					;
			CMP eax, 'N'			;
			JNZ useBPawn			;
			MOV eax, 'p'			;
			JMP startSwap			;
			useBPawn:				;
			MOV eax, 'n'			;

		startSwap:
		PUSH eax									;
		MOV eax, (MOVESTRUCT PTR [esi]).coord		;
		CALL SetSqrContent							;

		MOV eax, MP_TESTMATE
		CALL MoveProc
		TEST al, TRUE			; If checkmate, paint checkmate
		JNZ checkmate
		JMP continueGame

		checkmate:
		MOV (MOVESTRUCT PTR [esi]).uMsg, WM_SQR
		MOV (MOVESTRUCT PTR [esi]).sqrColor, CHECKMATEHL
		INVOKE SendMessageA,	hWndMain,
								WM_SQR,
								esi,
								NULL
		MOV eax, -1
		JMP bpDone

		continueGame:
		; Piece was pushed before MoveProc Call
		MOVZX eax, (MOVESTRUCT PTR [esi]).piece		; Restore king square
		PUSH eax									;
		MOv eax, (MOVESTRUCT PTR [esi]).coord		;
		CALL SetSqrContent							;
		JMP bpDone
		
	bpDone:
	POP ebp
	RET 4
OldBoardProc ENDP

CheckStatus PROC
	MOV al, isCheck
	RET
CheckStatus ENDP

; @ Desc:		Determines if king specified by isWhiteMove is in check
GetCheck PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG
; @ Return:		BYTE:	al		-	true if king is in check
	LOCAL bMsgCheck:BOARDMSG, ptrBMsgCheck:DWORD
	copyLocal SIZEOF BOARDMSG, eax, bMsgCheck
	MOV ptrBMsgCheck, eax

	MOV bMsgCheck.uMsg, CP_CHECKSTATUS
	MOVZX eax, bMsgCheck.curCoord
	PUSH OFFSET board
	CALL GetSqrContent
	MOV bMsgCheck.curPc, al
	MOVZX eax, bMsgCheck.prevCoord
	PUSH OFFSET board
	CALL GetSqrContent
	MOV bMsgCheck.prevPc, al
	MOV al, isWhiteMove
	MOV bMsgCheck.mv, al			; Pass whether it is white move or black move
	copyStruct SIZEOF BOARDMSG, ptrBMsgCheck, OFFSET boardPass
	MOV al, ADAPT_BOARDMSG
	CALL CheckAdapter				; Get check status
	MOV isCheck, al

	RET
GetCheck ENDP

GetCheckmate PROC
	LOCAL bMsg:BOARDMSG, ptrBMsg:DWORD, kTest:BOARDMSG, kPos:BOARDCOORD
	copyLocal SIZEOF BOARDMSG, eax, bMsg
	MOV ptrBMsg, eax
	PUSHM < edx, ecx, ebx >

	MOV al, WKING
	getOpColorPiece bMsg.prevPc, al
	MOV kTest.curPc, al
	MOV kTest.uMsg, CP_KINGPOS
	LEA eax, kTest
	copyStruct SIZEOF BOARDMSG, eax, OFFSET boardPass
	MOV al, ADAPT_BOARDMSG
	CALL CheckAdapter
	MOV kPos, ax

	XOR ax, ax
	updateBoard kPos, ax, OFFSET checkBoard
	getKingMoves kPos, kMoves
	PUSH eax
	MOVZX ecx, al
	MOV kTest.uMsg, CP_KINGCHECKED
	MOV kTest.uMsg, CP_KINGCHECKED
	JMP kMoveLoop

	startKMoveLoop:
		ADD esi, 2
		DEC ecx
		CMP ecx, NULL
		JNA endKMoveLoop
	kMoveLoop:
		MOV ax, WORD PTR [esi]
		MOV kTest.curCoord, ax
		PUSH OFFSET board
		CALL GetSqrContent
		MOV ah, al
		isDiffColor kTest.curPc, al
		TEST al, TRUE
		JZ startKMoveLoop
		CMP ah, NULL
		JNZ startKMoveLoop
		LEA eax, kTest
		copyStruct SIZEOF BOARDMSG, eax, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		TEST al, TRUE
		JNZ startKMoveLoop
		updateBoard kPos, kTest.curPc, OFFSET checkBoard
		JMP notCheckmate
	endKMoveLoop:
	updateBoard kPos, kTest.curPc, OFFSET checkBoard

	MOV al, WKING
	getSameColorPiece bMsg.prevPc, al
	MOV kTest.curPc, al
	MOV kTest.uMsg, CP_BLOCK

	MOV al, bMsg.prevPc
	charToLower al
	
	CMP al, 'p'
	JZ capt
	CMP al, 'n'
	JZ capt
	CMP al, 'b'
	JZ brqCM
	CMP al, 'q'
	JZ brqCM
	CMP al, 'r'
	JZ brqCM

		brqCM:
		MOV al, WKNIGHT
		getOpColorPiece bMsg.prevPc, al
		updateBoard kPos, al, OFFSET checkBoard

		MOV ax, bMsg.curCoord
		SUB al, kPos.x
		SUB ah, kPos.y
		MOV dx, ax
		getBInc ax
		CMP ax, FALSE
		JNZ gotInc
		MOV ax, dx
		getRInc ax
		CMP ax, FALSE
		JZ endBRQLoop
		gotInc:
		MOV bx, ax
		MOV dx, kPos

		MOV ch, WPAWN
		getOpColorPiece kTest.curPc, ch
		MOV cl, -1
		jmpIfBlack ch, bBlackPawn
		JMP brqLoop
		bBlackPawn:
			MOV cl, 1

		brqLoop:
			ADD dl, bl
			ADD dh, bh
			CMP dx, bMsg.curCoord
			JZ endBRQLoop
			PUSH edx

			findPawns:
				ADD dh, cl
				MOV ax, dx
				isValidSquare ax
				TEST ax, ax
				JZ noBlock
				MOV ax, dx
				PUSH OFFSET board
				CALL GetSqrContent
				CMP al, NULL
				JZ findPawns
				CMP al, ch
				JNZ noBlock

			foundPawn:
				MOV ax, [esp]
				MOV al, dh
				SUB al, ah
				CMP al, cl
				JZ blockPop
				SUB al, cl
				CMP al, cl
				JNZ noBlock
				jmpIfBlack ch, blackPawn
					CMP dh, 2
					JZ blockPop
					JMP noBlock
				blackPawn:
					CMP dh, 7
					JZ blockPop
					JMP noBlock

			blockPop:
				POP edx
				JMP block
			noBlock:
				POP edx
				MOV kTest.curCoord, dx
				LEA eax, kTest
				copyStruct SIZEOF BOARDMSG, eax, OFFSET boardPass
				MOV al, ADAPT_BOARDMSG
				CALL CheckAdapter
				TEST al, TRUE
				JNZ block
		JMP brqLoop

		endBRQLoop:
			MOV dl, FALSE
			JMP restoreKing
		block:
			MOV dl, TRUE
		restoreKing:
			MOV al, WKING
			getOpColorPiece bMsg.prevPc, al
			updateBoard kPos, al, OFFSET checkBoard
			TEST dl, TRUE
			JNZ notCheckmate

	capt:
		MOV kTest.uMsg, CP_KINGCHECKED
		MOV ax, bMsg.curCoord
		MOV kTest.curCoord, ax
		LEA eax, kTest
		copyStruct SIZEOF BOARDMSG, eax, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL CheckAdapter
		TEST al, TRUE
		JNZ notCheckmate
		JMP checkMate

	notCheckmate:
		MOV al, FALSE
		JMP done

	checkMate:
		MOV kTest.uMsg, WM_PAINTSQR
		MOV ax, kPos
		MOV kTest.curCoord, ax
		MOV al, WKING
		getOpColorPiece bMsg.prevPc, al
		MOV kTest.curPc, al
		MOV kTest.mv, MV_CHECKMATE
		LEA eax, kTest
		copyStruct SIZEOF BOARDMSG, eax, OFFSET boardPass
		MOV al, ADAPT_BOARDMSG
		CALL WndAdapter
		MOV al, TRUE
		JMP done

	done:
	MOV ebx, eax			; Save result before deallocMoves
	POP eax					; deallocate pMoves from stack
	deallocMoves al, ah		;
	MOV eax, ebx			; Restore result
	POPM < ebx, ecx, edx >
	RET
GetCheckmate ENDP

; @ Desc:		Checks if a move is valid through MoveProc
GetMove PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG
; @ Return:		BYTE:	al		-	true if move is valid, else false
	PUSH esi
	MOV esi, eax
	getMv TEXTEQU <(BOARDMSG PTR [esi])>

	MOV getMv.uMsg, MP_MOVE		; Message for checking if move is valid
	MOVZX eax, getMv.curCoord	; Get square content
	PUSH OFFSET board
	CALL GetSqrContent
	MOV getMv.curPc, al
	MOVZX eax, getMv.prevCoord
	PUSH OFFSET board
	CALL GetSqrContent
	MOV getMv.prevPc, al
	MOV al, isWhiteMove
	MOV getMv.mv, al			; Pass whether it is white move or black move

	copyStruct SIZEOF BOARDMSG, esi, OFFSET boardPass
	MOV al, ADAPT_BOARDMSG
	CALL MoveAdapter			; Get move validity

	POP esi
	RET
GetMove ENDP

;
isValidMove PROC
;	@ Return:	al - True if valid, else false
	; Check if prev selection was white
	MOVZX eax, prevHL.piece
	CMP al, 'Z'
	JNA prevWhite
	
	prevBlack:
	; Check if cur selection is white or empty
	MOV al, curHL.piece
	CMP al, 'Z'
	JNA validateMove
	JMP invalidMove

	prevWhite:
	; Check if cur selection is black or empty
	MOV al, curHL.piece
	CMP al, 'a'
	JNB validateMove
	CMP al, NULL
	JZ validateMove

	invalidMove:
	MOV al, FALSE
	JMP retMove

	; Cur selection has valid contents for move
	validateMove:
	XOR eax, eax
	CALL MoveProc
	retMove:
	RET
isValidMove ENDP

;
GetSqrColor PROC
;	@ Params:	ax - x coord
;				eax upper half - y coord
;	@ Return:	al - color code
	; Save registers
	PUSH ebx
	PUSH ecx

	MOVZX ebx, ax
	SHR eax, 16
	ADD eax, ebx

	; If even, then white
	TEST eax, 1
	JNZ whiteSqr

	; Else, black
	MOV eax, BLACK
	JMP gotColor

	whiteSqr:
	MOV eax, WHITE

	gotColor:
	; Restor registers
	POP ecx
	POP ebx
	RET
GetSqrColor ENDP

; TODO: remove initial test for old coord representation once it is no longer necessary
; @ Desc:		Gets the piece in the requested square or returns null for an empty square
GetSqrContent PROC
; @ Params:		BYTE:	al			-	x coord
;				BYTE:	ah			-	y coord
;				DWORD:	[ebp + 8]	-	ptr to BOARDSTRUCT
; @ Return:		BYTE:	al			-	piece code or null for empty
	PUSH ebp
	MOV ebp, esp
	PUSHM < esi, edx, ebx, eax >
	MOV esi, [ebp + 8]

	MOV bl, NUM_COLS		; Get offset of column of coord
	DEC al					;
	MUL bl					;
	MOVZX edx, al			;
	ADD esi, edx			;

	POP eax					; Get offset of piece
	DEC ah					;
	MOVZX ebx, ah			;
	ADD esi, ebx			;

	MOV al, BYTE PTR [esi]

	POPM < ebx, edx, esi, ebp >
	done:
	RET 4
GetSqrContent ENDP

;
isWhitePiece PROC
;	@ Params:	eax - piece
;	@ Ret:		eax - true if piece is white, false if black
	CMP al, 'a'
	JNB blackPiece
	
	MOV eax, TRUE
	JMP gotPieceColor

	blackPiece:
	MOV eax, FALSE
	gotPieceColor:
	RET
isWhitePiece ENDP

; @ Desc:		Modifies BOARDSTRUCTs with provided coords and pieces from BOARDMSG
SetMove PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG
; @ Return:		VOID
	LOCAL setMv:BOARDMSG, ptrSetMv:DWORD
	copyLocal SIZEOF BOARDMSG, eax, setMv
	MOV ptrSetMv, eax

	updateBoard setMv.curCoord, setMv.prevPc, OFFSET board
	updateBoard setMv.curCoord, setMv.prevPc, OFFSET moveBoard
	updateBoard setMv.curCoord, setMv.prevPc, OFFSET checkBoard

	MOV setMv.prevPc, NULL
	updateBoard setMv.prevCoord, setMv.prevPc, OFFSET board
	updateBoard setMv.prevCoord, setMv.prevPc, OFFSET moveBoard
	updateBoard setMv.prevCoord, setMv.prevPc, OFFSET checkBoard

	RET
SetMove ENDP

; @ Desc:		Determines which tracked move needs to be set and performs track
SetTrackedMove PROC
; @ Params:		BYTE:	ah		-	tracked move code or BOOL depending on case
;					@ Cases:	TM_FWD2		-	BOOL
;								TM_QSROOK	-	tracked move code
;								TM_KSROOK	-	tracked move code
;				DWORD:	[ebp + 8]	-	ptr to a BOARDMSG
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp
	PUSHM < edi, esi >
	MOV esi, [ebp + 8]

	MOV al, (BOARDMSG PTR [esi]).prevPc
	charToLower al
	
	CMP al, 'r'
	JZ setCastle
	CMP al, 'k'
	JZ setCastle
	CMP al, 'p'
	JZ setFwd2
	JMP done

	setFwd2:
		copyStruct SIZEOF BOARDMSG, esi, OFFSET lastFwd2
		MOV lastFwd2.uMsg, TRUE
		MOV al, lastFwd2.prevPc		; Set update curPiece to match board
		MOV lastFwd2.curPc, al		;
		JMP done

	setCastle:
		CMP ah, NULL
		JZ done
		jmpIfBlack (BOARDMSG PTR [esi]).prevPc, blackRook
			MOV edi, OFFSET wCastle
			JMP setCastleField
		blackRook:
			MOV edi, OFFSET bCastle
		setCastleField:
			CMP al, 'r'
			JNZ kingMove
				CMP ah, TM_QSROOK
				JNZ kingsideRookMove
					MOV (CASTLESTRUCT PTR [edi]).hasMovedQSRook, TRUE	; Queenside rook moved
					JMP done
				kingsideRookMove:
					MOV (CASTLESTRUCT PTR [edi]).hasMovedKSRook, TRUE	; Kingside rook moved
					JMP done
			kingMove:
				MOV (CASTLESTRUCT PTR [edi]).hasMovedKing, TRUE		; King has moved
				JMP done

	done:
	POPM < esi, edi, ebp >
	RET 4
SetTrackedMove ENDP

; @ Desc:		Sets the value at the specified board coordinate to the provided piece code
SetSqrContent PROC
; @ Params:		DWORD:	[ebp + 8]	-	ptr to a BOARDSTRUCT
;				WORD:	[ebp + 12]	-	a board coord
;				WORD:	[ebp + 14]	-	a piece code
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp
	PUSHM < esi, edx, ebx >

	MOV esi, [ebp + 8]				; BOARDSTRUCT ptr
	MOVZX eax, BYTE PTR [ebp + 12]	; board coord
	
	DEC al				; Get offset of column
	MOV bl, NUM_COLS	;
	MUL bl				;
	ADD esi, eax		;

	MOVZX eax, BYTE PTR [ebp + 13]	; Get offset of square
	DEC al							;
	ADD esi, eax					;

	MOV al, [ebp + 14]
	MOV [esi], al

	POPM < ebx, edx, esi >
	POP ebp
	RET 8
SetSqrContent ENDP

; @ Desc:		Returns info about a tracked move
TrackedMoveHandler PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG with passed info
; @ Return:		BYTE:	al		-	tracked move code
	LOCAL getTrackedCode:BOARDMSG, ptrGetTrackedCode:DWORD
	copyLocal SIZEOF BOARDMSG, eax, getTrackedCode
	MOV ptrGetTrackedCode, eax

	MOV al, getTrackedCode.prevPc
	charToLower al
	CMP al, 'p'
	JZ fwd2
	CMP al, 'k'
	JZ kMove

	fwd2:
		copyStruct SIZEOF BOARDMSG, OFFSET lastFwd2, OFFSET boardPass
		MOV al, TM_FWD2
		JMP done

	kMove:
		jmpIfBlack getTrackedCode.prevPc, blackKing
			MOV eax, wCastle
			JMP done
		blackKing:
			MOV eax, bCastle
			JMP done

	done:
	RET
TrackedMoveHandler ENDP

; @ Desc:		Updates tracked move variables that are updated after each move
UpdateTrackedMove PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG
; @ Return:		VOID
	PUSHM < esi, eax >
	MOV esi, eax

	MOV lastFwd2.uMsg, FALSE		; Set fwd2 to false; updated to again if was fwd2
	XOR isWhiteMove, TRUE			; Set to opposite color's move
	
	TEST isCheck, TRUE
	JZ next
	copyStruct SIZEOF BOARDMSG, esi, OFFSET boardPass
	MOV boardPass.uMsg, CP_KINGPOS
	MOV al, WKING
	getSameColorPiece (BOARDMSG PTR [esi]).prevPc, al
	MOV boardPass.curPc, al
	MOV al, ADAPT_BOARDMSG
	CALL CheckAdapter
	PUSH eax
	copyStruct SIZEOF BOARDMSG, esi, OFFSET boardPass
	POP eax
	MOV boardPass.uMsg, WM_PAINTSQR
	MOV boardPass.curCoord, ax
	MOV al, WKING
	getSameColorPiece (BOARDMSG PTR [esi]).prevPc, al
	MOV boardPass.curPc, al
	MOV boardPass.mv, MV_OFF
	MOV al, ADAPT_BOARDMSG
	CALL WndAdapter

	next:
	MOV al, (BOARDMSG PTR [esi]).prevPc
	charToLower al
	CMP al, 'k'
	JNZ done
		jmpIfBlack (BOARDMSG PTR [esi]).prevPc, blackKing
			MOV wCastle.hasMovedKing, TRUE
			JMP sendToCheckProc
		blackKing:
			MOV bCastle.hasMovedKing, TRUE
		sendToCheckProc:
		copyStruct SIZEOF BOARDMSG, esi, OFFSET boardPass
		MOV boardPass.uMsg, CP_TRACKEDMOVE
		MOV al, (BOARDMSG PTR [esi]).prevPc
		MOV boardPass.curPc, al
		MOV al, ADAPT_BOARDMSG
		MOV ah, TM_KMOVE
		CALL CheckAdapter

	done:
	POPM < eax, esi >
	RET
UpdateTrackedMove ENDP

END