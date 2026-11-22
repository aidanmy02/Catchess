INCLUDE Config.inc
INCLUDE Board.inc
INCLUDE BoardDef.inc
INCLUDE BoardStructs.inc
INCLUDE Chess.inc

INFINITE EQU 0FFFFFFFFh

; Source: https://learn.microsoft.com/en-us/windows/win32/api/synchapi/nf-synchapi-signalobjectandwait
;		  https://learn.microsoft.com/en-us/windows/win32/sync/wait-functions
WaitForSingleObject PROTO,	hHandle:DWORD,
							dwMilliseconds:DWORD

.code
InitBoard PROC
	MOV ecx, NUM_COLS	; Outer loop over columns
	INC ecx				;

	startCol:
		LOOP loopCol
		JMP endCol
	loopCol:
		PUSH ecx			; Save outer loop counter
		MOV ecx, NUM_ROWS	; Inner loop over rows
		INC ecx				;
		startRow:
			LOOP loopRow
			JMP endRow
		loopRow:
		JMP startRow
		endRow:
		POP ecx				; Restore outer loop counter
	JMP startCol
	endCol:
	RET
InitBoard ENDP

END