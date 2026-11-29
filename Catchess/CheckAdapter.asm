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

EXTERN CheckProc:PROTO

EXTERN boardPass:BOARDMSG
EXTERN checkPass:CHECKMSG

.code
; @ Dest:		Converts data to a compatible format and passes it to CheckProc
CheckAdapter PROC
; @ Params:		BYTE:	al		-	Code of struct to be converted
; @ Return:		Returns values in struct specified by code
	LOCAL checkBuf:CHECKMSG, ptrCheckBuf:DWORD
	PUSH esi

	CMP al, ADAPT_BOARDMSG
	JZ adaptBoardMsg
	CMP al, ADAPT_CHECKMSG
	JZ adaptCheckMsg
	JMP done
	
	adaptBoardMsg:
		allocLocalStruct BOARDMSG
		MOV esi, eax
		passedMsg EQU (BOARDMSG PTR [esi])
		copyStruct SIZEOF BOARDMSG, OFFSET boardPass, esi
		LEA eax, checkBuf			; Push CHECKMSG param
		MOV ptrCheckBuf, eax		;
		PUSH ptrCheckBuf			;
		PUSH esi					; Push BOARDMSG param
		CALL BoardToCheck
		deallocLocalStruct BOARDMSG
	JMP sendMsg

	adaptCheckMsg:
		copyStruct OFFSET CHECKMSG, esi, ptrCheckBuf
	JMP sendMsg

	sendMsg:
		copyStruct SIZEOF CHECKMSG, ptrCheckBuf, OFFSET checkPass
		MOV eax, OFFSET checkPass
		CALL CheckProc
		CALL ReturnHandler
		JMP done

	done:
	POP esi
	RET
CheckAdapter ENDP

; @ Desc:		Handles message conversion for BOARDMSG to CHECKMSG
BoardToCheck PROC
; @ Params:		PTR:	[ebp + 8]	-	ptr to BOARDMSG buffer
;				PTR:	[ebp + 12]	-	ptr to CHECKMSG buffer
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp

	bBufPtr EQU DWORD PTR [ebp + 8]
	bBuf	EQU (BOARDMSG PTR bBufPtr)
	cBufPtr EQU DWORD PTR [ebp + 12]
	cBuf	EQU (BOARDMSG PTR cBufPtr)
	
	copyStruct SIZEOF BOARDMSG, bBufPtr, cBufPtr

	POP ebp
	RET 8
BoardToCheck ENDP

; @ Desc:		Handles returns
ReturnHandler PROC
; @ Params:		DWORD:	eax			-	a case dependent return val
;				PTR:	[ebp + 8]	-	ptr to a CHECKMSG
; @ Return:		Returns values in passed CHECKMSG
	PUSH ebp
	MOV ebp, esp
	cMsg TEXTEQU <(CHECKMSG PTR [ebp + 8])>

	CMP cMsg.uMsg, CP_KINGPOS
	JZ sendKingPos

	sendKingPos:
		MOV cMsg.curCoord, ax
	JMP done

	done:
	POP ebp
	RET
ReturnHandler ENDP

END