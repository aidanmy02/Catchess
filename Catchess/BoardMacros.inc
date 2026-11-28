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