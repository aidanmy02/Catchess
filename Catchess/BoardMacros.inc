; @ Desc:		Allocates a local struct for a tracked move
tmLocalAlloc MACRO tmCode
; @ Params:		BYTE:	tmCode	-	tracked move code
; @ Result:		DWORD:	eax		-	ptr to local struct or variable
	LOCAL fwd2
	CMP tmCode, TM_FWD2
	JZ fwd2

	fwd2:
		allocLocalStruct BOARDMSG
ENDM

; @ Desc:		Updates the specified position with the input pc
updateBoard MACRO bc, pc, ptrBoard
; @ Params:		WORD:	bc			-	board coord
;				BYTE:	pc			-	a piece code
;				PTR:	ptrBoard	-	ptr to a BOARDSTRUCT
	PUSHM < esi, ebx, eax, ptrBoard, bc >	; Move args into registers
	MOVZX ax, pc							;
	POPM < bx, esi >						;
	PUSHM < ax, bx, esi >
	CALL SetSqrContent
	POPM < eax, ebx, esi >
ENDM