INCLUDE Config.inc
INCLUDE AdapterDef.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE CheckStructs.inc
INCLUDE Macros.inc

PUBLIC CheckProc

PUBLIC checkPass

EXTERN CheckCheck:PROTO
EXTERN CheckDiscovery:PROTO
EXTERN GetKingPos:PROTO
EXTERN KingChecked:PROTO
EXTERN SendCheck:PROTO
EXTERN UpdateKingPos:PROTO

.data
checkBoard		BOARDSTRUCT		<>		; Mirrors the board in BoardProc

checkPass		CHECKMSG		<>		; For passing info to CheckAdapter
checkRet		CHECKMSG		<>		; For passing info back to check checking procedures

.code
; @ Desc:		Entry point for board related operations and calls
CheckProc PROC
; @ Params:		DWORD:	eax		-	ptr to a BOARDMSG struct
; @ Return:		DWORD:	eax		-	varies based on uMsg; if not listed below, VOID
; @ Cases:		
	LOCAL cMsg:CHECKMSG, ptrCMsg:DWORD
	copyLocal SIZEOF CHECKMSG, eax, cMsg
	MOV ptrCMsg, eax

	CMP cMsg.uMsg, CP_CHECKSTATUS
	JZ checkStatus
	CMP cMsg.uMsg, CP_KINGPOS
	JZ kingPos
	CMP cMsg.uMsg, CP_KINGCHECKED
	JZ kChecked
	CMP cMsg.uMsg, CP_TRACKEDMOVE
	JZ trackedMove
	JMP done

	checkStatus:
		LEA eax, cMsg
		CALL CheckCheck
		TEST al, TRUE
		JNZ isCheck
			SUB esp, SIZEOF CHECKMSG
			MOV esi, esp
			copyStruct SIZEOF CHECKMSG, ptrCMsg, esi
			MOV al, WKING
			getOpColorPiece cMsg.pc, al
			MOV (CHECKMSG PTR [esi]).pc, al
			MOV eax, esi
			CALL CheckDiscovery
			ADD esp, SIZEOF CHECKMSG
			TEST al, TRUE
			JZ done
		isCheck:
			MOV al, cMsg.pc
			CALL SendCheck
	JMP done

	kChecked:
		LEA eax, cMsg
		CALL KingChecked
	JMP done

	kingPos:
		MOV al, cMsg.pc
		CALL GetKingPos
	JMP done

	trackedMove:
		MOV al, cMsg.cStatus
		CMP al, TM_KMOVE
		JZ kMove

		kMove:
			LEA eax, cMsg
			CALL UpdateKingPos
	JMP done

	done:
	RET
CheckProc ENDP
END