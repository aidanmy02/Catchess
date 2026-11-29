INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE Macros.inc
INCLUDE ChessStructs.inc
INCLUDE MoveStructs.inc
EXTERN OldMoveProc:PROTO

PUBLIC MoveProc

PUBLIC moveBoard
PUBLIC moveRet

EXTERN IsTurn:PROTO
EXTERN MoveCheck:PROTO

EXTERN BoardAdapter:PROTO

EXTERN movePass:MOVEMSG

.data
moveBoard	BOARDSTRUCT		<>		; Mirrors the board in BoardProc

moveRet		MOVEMSG			<>		; For passing info back to move checking procedures

.code
; @ Desc:		Entry point for all move related operations and calls
MoveProc PROC
; @ Params:		DWORD:	eax		-	ptr to a MOVEMSG struct
; @ Return:		DWORD:	eax		-	varies by uMsg
; @ Cases:		MP_MOVE:
;					@ Return	-	BYTE:	al		-	TRUE if move is valid, else FALSE
;									BYTE:	ah		-	TRUE if special case, else FALSE
;				MP_TRACKEDMOVE:
;					@ Cases:	-	TM_FWD2
;						@ Return:	DWORD:	eax		-	ptr to MoveMsg
	LOCAL mvMsg:MOVEMSG, ptrMvMsg:DWORD
	copyLocal SIZEOF MOVEMSG, eax, mvMsg
	MOV ptrMvMsg, eax

	CMP mvMsg.uMsg, MP_MOVE
	JZ mv
	CMP mvMsg.uMsg, MP_TRACKEDMOVE
	JZ trackedMv
	CMP mvMsg.uMsg, MP_ENPASSANT
	JZ enPassant

	enPassant:
		MOV mvMsg.uMsg, BP_ENPASSANT
		copyStruct SIZEOF MOVEMSG, ptrMvMsg, OFFSET movePass
		MOV al, ADAPT_MOVEMSG
		CALL BoardAdapter
		JMP done

	mv:
		MOV ah, mvMsg.prevPc		; If source square is empty, then not move
		CMP ah, NULL				;
		JZ invalid					;
		MOV al, mvMsg.isWhiteMv		; If not turn, then not move
		CALL IsTurn					;
		TEST al, TRUE				;
		JNZ mvCheck					;
		invalid:
			MOV al, FALSE			;
			JMP done				;
		mvCheck:
			MOV eax, ptrMvMsg
			CALL MoveCheck
		JMP done

	trackedMv:
		MOV mvMsg.uMsg, BP_TRACKEDMOVE
		copyStruct SIZEOF MOVEMSG, ptrMvMsg, OFFSET movePass
		MOV al, ADAPT_MOVEMSG
		CALL BoardAdapter
		CALL ReturnHandler
		JMP done

	done:
	RET
MoveProc ENDP

; @ Desc:		Handles returns for MoveProc depending on uMsg
ReturnHandler PROC
; @ Params:		DWORD:	eax		-	varies by uMsg
; @ Return:		DWORD:	eax		-	varies by uMsg
; @ Cases:		MP_TRACKEDMOVE:
;					@ Cases:	-	BYTE:	al		-	TM_FWD2
;						@ Return:	DWORD:	eax		-	ptr to MoveMsg
	CMP movePass.uMsg, MP_TRACKEDMOVE
	JZ trackedMove
	
	trackedMove:
		CMP al, TM_FWD2
		JZ fwd2

		fwd2:
			copyStruct SIZEOF MOVEMSG, OFFSET movePass, OFFSET moveRet
			JMP done
	
	done:
	RET
ReturnHandler ENDP

END