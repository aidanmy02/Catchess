INCLUDE Config.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE AdapterDef.inc
INCLUDE AdapterMacros.inc
INCLUDE Board.inc
INCLUDE BoardDef.inc
INCLUDE BoardMacros.inc
INCLUDE BoardStructs.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc

PUBLIC CheckAdapter

EXTERN boardPass:BOARDMSG

.code
; @ Dest:		Converts data to a compatible format and passes it to CheckProc
CheckAdapter PROC
; @ Params:		BYTE:	al		-	Code of struct to be converted
; @ Return:		Returns values in struct specified by code
	LOCAL checkBuf:CHECKMSG, ptrCheckBuf:DWORD
	PUSH esi

	CMP al, ADAPT_BOARDMSG
	JZ adaptBoardMsg
	JMP done
	
	adaptBoardMsg:
		allocLocalStruct BOARDMSG
		MOV esi, eax
		passedMsg EQU (BOARDMSG PTR [esi])
		copyStruct SIZEOF BOARDMSG, OFFSET boardPass, esi

	done:
	POP esi
	RET
CheckAdapter ENDP
END