INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE Board.inc
INCLUDE BoardStructs.inc
INCLUDE BoardDef.inc
INCLUDE AdapterDef.inc

PUBLIC board
PUBLIC curHL
PUBLIC prevHL
PUBLIC isWhiteMove
PUBLIC GetSqrContent
PUBLIC isWhitePiece
PUBLIC OldBoardProc

EXTERN MoveProc:PROTO
EXTERN checkMove:MOVESTRUCT

numCols EQU 8
numRows EQU 8

.data
; Initialize board
board BOARDSTRUCT <>

; For initialization
move MOVESTRUCT <>
curHL MOVESTRUCT <>
prevHL MOVESTRUCT <,<NULL,NULL>,,>

isWhiteMove BYTE TRUE		; BOOL: Game starts with white move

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

OldInitBoard PROC
	; Loop over all columns
	MOV ecx, numCols
	INC ecx
	MOV esi, OFFSET move	; Use esi to keep track of the current field of each MOVESTRUCT

	startCol:
	LOOP loopCol
	JMP endLoop
	loopCol:
		; Copy ecx into edx to use for move.coord.x and save before inner loop
		MOV ebx, ecx

		; Inner loop count
		MOV ecx, numRows
		INC ecx

		startRow:
		LOOP loopRow
		JMP endRow
		loopRow:
			; Set uMsg
			MOV move.uMsg, WM_SQR
			; Set x coordinate of board
			MOV move.coord.x, bx		; ebx contains col
			; Set y coordinate of board
			MOV move.coord.y, cx		; ecx contains row

			; Set piece
			MOV eax, move.coord
			CALL GetSqrContent
			MOV move.piece, al

			; Get square Color
			MOV eax, move.coord
			CALL GetSqrColor
			MOV move.sqrColor, al
			
			; Save counters
			PUSH ebx
			PUSH ecx
			; Save current address
			PUSH esi

			; Send WM_PAINT message to GetMessage
			INVOKE SendMessageA,	hWndMain,\			; hWnd
									WM_SQR,\			; uMsg
									esi,\				; wParam
									NULL				; lParam
			
			POP esi
			POP ecx
			POP ebx
		JMP startRow
		endRow:
		; Return outer loop counter to ecx
		MOV ecx, ebx
	JMP startCol

	endLoop:
	RET
OldInitBoard ENDP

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
; @ Return:		BYTE:	al			-	piece code or null for empty
	TEST eax, 0FFFF0000h
	JZ getCont
	CALL OldGetSqrContent
	JMP done
	getCont:
	PUSHREG < esi, edx, ebx, eax >
	MOV esi, OFFSET board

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

	POPREG < ebx, edx, esi >
	done:
	RET
GetSqrContent ENDP

;
OldGetSqrContent PROC
;	@ Params:	ax - x coord
;				eax upper half - y coord
;
;	@ Return:	al - piece
	; Save registers
	PUSH ebx
	PUSH ecx
	PUSH edx

	; Get coords out of eax
	MOVZX ebx, ax
	SHR eax, 16
	MOV ecx, eax

	; Get column offset
	MOV eax, numCols
	DEC ebx			; 0-based index
	XOR edx, edx
	MUL ebx
	INC ebx			; restore ebx to 1-based index
	; Add row offset
	ADD eax, ecx
	DEC eax			; 0-based index

	; Get piece
	ADD eax, OFFSET board
	MOV al, [eax]

	; Restore registers
	POP edx
	POP ecx
	POP ebx
	RET
OldGetSqrContent ENDP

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

;
SetSqrContent PROC
;	@ Params:	ax - x coord
;				eax upper half - y coord
;				stack - piece
;
;	@ Return:	al - piece
	PUSH ebp
	MOV ebp, esp

	; Save registers
	PUSH esi
	PUSH ebx
	PUSH ecx
	PUSH edx

	; Get coords out of eax
	MOVZX ebx, ax
	SHR eax, 16
	MOV ecx, eax

	; Get column offset
	MOV eax, numCols
	DEC ebx			; 0-based index
	XOR edx, edx
	MUL ebx
	INC ebx			; restore ebx to 1-based index
	; Add row offset
	ADD eax, ecx
	DEC eax			; 0-based index

	; Set piece
	ADD eax, OFFSET board
	MOV esi, eax
	MOV al, [ebp + 8]
	MOV [esi], al

	; Restore registers
	POP edx
	POP ecx
	POP ebx
	POP esi
	POP ebp
	RET 4
SetSqrContent ENDP

END