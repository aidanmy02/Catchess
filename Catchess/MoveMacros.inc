; @ Desc:		Jumps to the label specified by the parameter if a piece is black
jmpIfBlack MACRO pc, lbl
; @ Params:		BYTE | WORD | DWORD:	pc	-	a register or memory location containing a piece code
; @ Restult:	Jumps to label if piece is black
	CMP pc, 'a'
	JNB lbl
ENDM