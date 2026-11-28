; @ Desc:		Jumps to the label specified by the parameter if a piece is black
jmpIfBlack MACRO pc, lbl
; @ Params:		BYTE | WORD | DWORD:	pc	-	a register or memory location containing a piece code
; @ Result:	Jumps to label if piece is black
	CMP pc, 'a'
	JNB lbl
ENDM

; @ Desc:		Determines if two pieces are different colors
isDiffColor MACRO pc1, pc2
; @ Params:		BYTE:	pc1		-	piece code
;				BYTE:	pc1		-	piece code
; @ Result:		BYTE:	al		-	TRUE if different colors, else FALSE
; @ Comments:	If pc1 or pc2 is NULL, considered diff colors
	LOCAL same, diff, blackpc1, done
	IFIDNI <pc2>, <al>
		PUSH ebx
		PUSH eax
		MOV al, pc1
		POP ebx
		MOV ah, bl
		POP ebx
	ELSE
		MOV al, pc1
		MOV ah, pc2
	ENDIF

	jmpIfBlack pc1, blackPc1
		CMP ah, 'a'		; If pc1 not black and pc2 black, then diff
		JNB diff		;
		CMP al, NULL	; If pc1 not black and pc1 NULL, then diff
		JZ diff			;
		CMP ah, NULL	; If pc1 not black and pc2 NULL, then diff
		JZ diff			;
		JMP same
	blackPc1:
		CMP ah, 'Z'		; If pc1 black and pc2 not black, then diff
		JNA diff		;
		JMP same

	same:
		MOV al, FALSE
		JMP done
	diff:
		MOV al, TRUE
		JMP done
done:
ENDM

; @ Desc:		Gets the correct increment based on the rook movement and diff coord
getBInc MACRO dCoord
; @ Params:		WORD:	dCoord		-	diff between destination and source square
; @ Result:		BYTE:	al			-	FALSE if not valid, else forward or backward diff
;				WORD:	dCoord		-	correct increment or FALSE if not valid
; @ Comments:	eax and dCoord are overwritten
	LOCAL setInc, setFW, setBW, setFWP, setBWP, done
	PUSHM < dCoord, dCoord >	; one push for move, one for save
	POP ax

	mathAbs al			; If diff of absolute values of x and y not the same, then invalid
	mathAbs ah			;
	CMP al, NULL		; If (al and ah not equal) or (al or ah) NULL, invalid
	JZ invalid			;
		CMP al, ah		;
		JZ setInc		;
	invalid:
		POP ax				; Pop dCoord to realign stack
		MOV al, FALSE		; Invalid move
		JMP done

	setInc:
		POP ax			; If x change is positive, set a forward increment
		CMP al, NULL	;
		JNL setFW		;
			CMP ah, NULL
			JNG setBWP
				MOV ax, BNEG
				JMP done
			setBWP:
				MOV ax, BPOS
				JMP done
		setFW:
			CMP ah, NULL
			JNL setFWP
				MOV ax, FNEG
				JMP done
			setFWP:
				MOV ax, FPOS
				JMP done

done:
ENDM

; @ Desc:		Gets the correct increment based on the rook movement and diff coord
getRInc MACRO dCoord
; @ Params:		WORD:	dCoord		-	diff between destination and source square
; @ Result:		BYTE:	al			-	FALSE if not valid, else vertical or horizontal diff
;				WORD:	dCoord		-	correct increment or FALSE if not valid
; @ Comments:	eax and dCoord are overwritten
	LOCAL setV, setH, setVI, setHI, done
	PUSH dCoord
	POP ax

	CMP al, NULL
	JZ setV
	CMP ah, NULL
	JZ setH
	MOV al, FALSE
	JMP done
		
	setV:
		MOV al, ah
		CMP al, NULL
		JG setVI
			MOV dCoord, VNEG
			JMP done
		setVI:
			MOV dCoord, VPOS
			JMP done
	setH:
		CMP al, NULL
		JG setHI
			MOV dCoord, HNEG
			JMP done
		setHI:
			MOV dCoord, HPOS
			JMP done

done:
ENDM

; @ Desc:		Determines if a board coord is a valid square
isValidSquare MACRO bc
; @ Param:		DWORD:	bc	-	board coord
; @ Result:		DOWRD:	bc	-	BOOL - TRUE if valid square, else false
	LOCAL invalid, done
	CMP al, NULL		; If x less than 1, invalid
	JNA invalid			;
	CMP al, NUM_COLS	; If x greater than num cols, then invalid
	JA invalid			;
	CMP ah, NULL		; If y less than 1, invalid
	JNA invalid			; 
	CMP ah, NUM_ROWS	; If y greater than num rows, then invalid
	JA invalid			;
		MOV bc, TRUE
		JMP done
	invalid:
		MOV bc, FALSE

done:
ENDM