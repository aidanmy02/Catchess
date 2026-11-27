INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE Board.inc
INCLUDE BoardDef.inc
INCLUDE BoardStructs.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessStructs.inc
PUBLIC InitBoard
INFINITE EQU 0FFFFFFFFh
EXTERN board:BOARDSTRUCT
; Procedures
EXTERN BoardAdapter:PROTO
EXTERN GetSqrContent:PROTO
EXTERN WndAdapter:PROTO

; Structs
EXTERN boardPass:BOARDMSG

; Source: https://learn.microsoft.com/en-us/windows/win32/api/synchapi/nf-synchapi-signalobjectandwait
;		  https://learn.microsoft.com/en-us/windows/win32/sync/wait-functions
WaitForSingleObject PROTO,	hHandle:DWORD,
							dwMilliseconds:DWORD

.code
; @ Desc:		Initilizes the board in the window by sending the inital configuration of the board
;					to WndProc
InitBoard PROC
; @ Params:		DWORD:	[esp + 8]	-	handle to a semaphore
; @ Return:		VOID
; @ Comments:	Accessed through a thread, exits thread at end of initialization loop
	PUSH ebp
	MOV ebp, esp
	PUSHAD
	
	MOV eax, [ebp + 8]					; Get semaphore handle
	INVOKE WaitForSingleObject,	eax,		; hHandle
								INFINITE	; dwMilliseconds

	MOV ecx, NUM_COLS	; Outer loop over columns
	INC ecx				;
	XOR ebx, ebx
	MOV boardPass.uMsg, WM_PAINTSQR	; Set uMsg to WM_SQR for all calls
	MOV boardPass.mv, MV_OFF		; Set mv to MV_INVALID for all calls

	startCol:
		LOOP loopCol
		JMP endCol
	loopCol:
		MOV bl, cl			; Save outer loop counter
		MOV ecx, NUM_ROWS	; Inner loop over rows
		INC ecx				;
		startRow:
			LOOP loopRow
			JMP endRow
		loopRow:
			MOV boardPass.curCoord.x, bl	; Set coord
			MOV boardPass.curCoord.y, cl	;
			
			; TODO revert to ax when old coord system is gone
			MOVZX eax, boardPass.curCoord	; Get piece
			PUSH OFFSET board				;
			CALL GetSqrContent			;
			MOV boardPass.curPc, al		;
			
			MOV al, ADAPT_BOARDMSG
			CALL WndAdapter

		JMP startRow
		endRow:
		MOV cl, bl				; Restore outer loop counter
	JMP startCol
	endCol:

	INVOKE ExitThread,		NULL

	POPAD
	POP ebp
	RET 4
InitBoard ENDP

END