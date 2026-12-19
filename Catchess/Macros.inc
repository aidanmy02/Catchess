; @ Desc:		Copies a value into a local variable
copyLocal MACRO size:REQ, hSrc:REQ, localDest:REQ
; @ Params:		DWORD:	size		-	size in bytes of the data to be copied
;				DWORD:	hSrc		-	ptr to the source data
;				STRUCT:	localDest	-	data of the same type or struct type as hSrc specified
;											by the local label
; @ Result:		DWORD:	eax			-	ptr to local variable
	PUSHM < edi, esi, ecx, size, hSrc >	; Save registers

	POPM < esi, ecx >					; Move params into registers
	LEA edi, localDest
	copyStruct size, esi, edi
	MOV eax, edi

	POPM < ecx, esi, edi >
ENDM

; @ Description: Copies data from one struct to another of the same type
copyStruct MACRO structType, src, dest
; @ Params:		STRUCT:		structType	-	type of struct to copy
;				LABEL:		src			-	name of source struct
;				LABEL:		dest		-	name of destination struct
; @ Result:		Data from source struct copied to destination struct
; @ Comments:	Struct can be on heap or local
	PUSHM < edi, esi, ecx >
	MOV ecx, SIZEOF structType		; Load args into regs
	LEA esi, src					;
	LEA edi, dest					;
	REP MOVSB						; Copy 
	POPM < ecx, esi, edi >
ENDM

; @ Desc:		Creates a local struct of the specified type with the specified label
allocLocalStruct MACRO structType:REQ
; @ Params:		STRUCT:		structType		-	type of struct to create
; @ Result:		DWORD:		eax				-	ptr to struct
	MOV eax, SIZEOF structType	; Make struct size align with 
	stackAlign eax
	SUB esp, eax
	MOV eax, esp
ENDM

; @ Dest:		Converts a character to lower case
charToLower MACRO c:REQ
; @ Params:		BYTE:	c	-	a character
; @ Result:		BYTE:	c	-	lower case character
; @ Comments:	If already lower case, remains lower case
	OR c, 20h
ENDM

; @ Dest:		Converts a character to upper case
charToUpper MACRO c:REQ
; @ Params:		BYTE:	c	-	a character
; @ Result:		BYTE:	c	-	upper case character
; @ Comments:	If already upper case, remains upper case
	AND c, 0DFh
ENDM

; @ Desc:		If lower case, converts to upper case and vice versa
charToggle MACRO c:REQ
; @ Params:		BYTE:	c	-	a character
; @ Result:		BYTE:	c	-	toggled character
	MOV al, c
	XOR al, 20h
	MOV c, al
ENDM

; @ Desc:		Checks for an error
checkError MACRO errType, errCode
; @ Params:		DWORD:	eax			-	Value to be tested
;				BYTE:	errType		-	Type of error
;				BYTE:	errCode		-	Error code
; @ Result:		DWORD:	eax			-	If no error, eax holds its initial value
; @ Comments:	If there is an error, the program terminates in ErrorProc
;				errType and errCode values declared with EQU
	PUSH eax
	MOV al, errType
	MOV ah, errCode
	CALL ErrorProc
ENDM

; @ Desc:		Creates a local struct of the specified type with the specified label
deallocLocalStruct MACRO structType:REQ
; @ Params:		STRUCT:		structType		-	type of struct to create
; @ Result:		VOID
	MOV eax, SIZEOF structType	; Make struct size align with 
	stackAlign eax
	ADD esp, eax
ENDM

; @ Desc:		exchanges the value of two registers and/or memory locations
exchange MACRO val1:REQ, val2:REQ
; @ Params:		BYTE | WORD | DWORD:	val1	-	a register or memory location
;				BYTE | WORD | DWORD:	val2	-	a register or memory location
; @ Result:		val1, val2 exchanged values
; @ Comments:	For byte parameters, edx byte registers cannot be parameters
	PUSH edx
	IF TYPE val1 EQ TYPE BYTE
		byteExchange val1, val2
	ELSE
		PUSH val1
		PUSH val2
		POP val1
		POP val2
	ENDIF
	POP edx
ENDM

; @ Desc:		helper macro for exchange macro
byteExchange MACRO val1:REQ, val2:REQ
; @ Params:		BYTE:	val1	-	a register or memory location
;				BYTE:	val2	-	a register or memory location
; @ Result:		val1, val2 exchanged values
; @ Comments:	edx byte registers cannot be parameters
	PUSH edx
	MOV dl, val1
	MOV dh, val2
	MOV val1, dh
	MOV val2, dl
	POP edx
ENDM

; @ Desc:		Moves stack parameters of a procedure into registers/mem locations
getParams MACRO paramPtr:REQ, labels:REQ
; @ Args:		PTR:			paramPtr	-	ptr to stack according to STDCALL calling convention
;												([paramPtr + 8] points to first param)
;												Cannot be ebp due conflicts with macro args
;				TEXT_LITERAL:	rms			-	WORD | DWORD registers or memory locations
; @ Result:		Stack parameters moved into specified regs/mems
; @ Comments:	paramPtr cannot be one of the regs/mems in rms
;				Follows STDCALL calling convention; first param must be located at [paramPtr + 8]
	PUSH paramPtr
	ADD paramPtr, TYPE DWORD * 2	; Start at [paramPtr + 8]

	FOR lbl in <labels>
		
		ADD paramPtr, TYPE paramPtr	; Increment ptr
	ENDM

	POP paramPtr
ENDM

; @ Desc:		Allocates a single local variable
LOCALDEF MACRO lbl:REQ, type:REQ, stackPtr:REQ
; @ Args:		LABEL:		labels		-	label for local variable
;				TYPE:		types		-	type of local variable
;				PTR:		stackPtr	-	register pointing to stack space
; @ Return:		Size of allocated space
	lbl TEXTEQU (type PTR [stackPtr])	; Allocate local variable
	EXITM SIZEOF type
ENDM

; @ Desc:		Allocates local variables on stack according to STDCALL calling convention
LOCALM MACRO vars:REQ, stackPtr
; @ Args:		LIST:TEXT_LIT		vars		-	test literal with a label and type, e.g. < varName, DWORD >
;				PTR:				stackPtr	-	register pointing to stack space
;				BYTE|WORD|DWORD:	size		-	reg/mem to return local stack space size in
; @ Result:		Local variables are allocated on the stack
; @ Comments:	[stackPtr - 4] is always the total size on stack; parameters start after
;				If stackPtr is not provided, the method assumes STDCALL convention and uses ebp
;				If size is not provided, no size is returned in the register
	LOCAL stackReg, size

	IFNB <stackPtr>					; Set register used as stack base ptr
		stackReg EQU <stackPtr>		;
	ELSE							;
		stackReg EQU <ebp>			;
	ENDIF							;

	SUB esp, 4
	size EQU DWORD PTR [stackReg - 4]
	FOR var, <vars>
		curSize = LOCALDEF var, stackReg
		ADD size, curSize
	ENDM
	POP ebx
ENDM

; @ Desc:		produces absolute value of a value
mathAbs MACRO val
; @ Params:		BYTE | WORD | DWORD		val		-	a register or memory location
; @ Result:		val contains absolute value
	LOCAL done
	CMP val, 0
	JG done
	NEG val
done:
ENDM

; @ Desc:		adds two DWORD or WORD coords
mathAddCoords MACRO coord1, coord2
; @ Params:		WORD | DWORD:	coord1		-	a coord
;				WORD | DWORD:	coord2		-	a coord
; @ Result:		WORD | DWORD:	ax | eax	-	added coords
; @ Result:		Overwrites eax
	IF TYPE coord1 EQ TYPE DWORD
		; TODO: implement this
	ELSE
		PUSHM < ebx, coord2, coord1 >
		POPM < ax, bx >
		ADD al, bl
		ADD ah, bh
		POP ebx
	ENDIF
ENDM

; @ Desc:		gives absolute value of the difference between two values
mathAbsDiff MACRO val1, val2
; @ Params:		BYTE | WORD | DWORD		val1	-	a register or memory location
;				BYTE | WORD | DWORD		val2	-	a register or memory location
; @ Result:		eax contains abs diff
; @ Comments:	params must be same size
	PUSH ebx
	IF TYPE val1 EQ TYPE DWORD
		PUSHM < val2, val1 >
		POPM < eax, ebx >
	ELSEIF TYPE val1 EQ TYPE WORD
		PUSHM < val2, val1 >
		XOR eax, eax
		XOR ebx, ebx
		POPM < ax, bx >
	ELSE
		IFIDNI <val2>, <al>
			MOV ah, val1
			MOVZX ebx, val2
			MOVZX eax, ah
		ELSE
			MOV al, val1
			MOVZX ebx, val2
			AND eax, 0FFh
		ENDIF
	ENDIF
	
	SUB eax, ebx
	mathAbs eax
	POP ebx
ENDM

; @ Desc:		gives absolute value of the difference between two values
mathDiff MACRO val1, val2
; @ Params:		BYTE | WORD | DWORD		val1	-	a register or memory location
;				BYTE | WORD | DWORD		val2	-	a register or memory location
; @ Result:		eax contains abs diff
; @ Comments:	params must be same size
	PUSH ebx
	IF TYPE val1 EQ TYPE DWORD
		PUSHM < val2, val1 >
		POPM < eax, ebx >
	ELSEIF TYPE val1 EQ TYPE WORD
		PUSHM < val2, val1 >
		XOR eax, eax
		XOR ebx, ebx
		POPM < ax, bx >
	ELSE
		IFIDNI <val2>, <al>
			MOV ah, val1
			MOVZX ebx, val2
			MOVZX eax, ah
		ELSE
			MOV al, val1
			MOVZX ebx, val2
			AND eax, 0FFh
		ENDIF
	ENDIF

	SUB eax, ebx
	POP ebx
ENDM

; @ Desc:		Moves a value into a 8, 16, or 32 bit register
MOVM MACRO reg:REQ, val:REQ
; @ Params:		BYTE | WORD | DWORD:	reg		-	a register
;				BYTE | WORD | DWORD:	val		-	a register or memory location
; @ Result:		reg contains val with zero extension if 8 or 16 bit register and smaller value
; @ Comments:	val must be less than or same size as reg
	IF TYPE reg NE TYPE val
		MOVZX reg, val
	ELSE
		MOV reg, val
	ENDIF
ENDM

; @ Description: Restores all registers after a PUSHAD instruction except eax, which is kept the same
POPADRET MACRO
; @ Params:		DWORD:	eax		-	Value to be saved
; @ Result:		All registers restored except eax, which has its initial value
; @ Req:		Can only be called where a POPAD instruction can
; @ Comments:	Used to save registers during syscalls while not corrupting the return value of the syscall
	MOV [esp + 28], eax
	POPAD
ENDM

; @ Desc:		Pushes all registers that are provided in a delimiter
PUSHM MACRO	regs:REQ
; @ Params:		DWORD:	regs	-	delimiter containing registers to be pushed
; @ Result:		Registers pushed on stack
; @ Comments:	Use POPM macro to pop registers from stack
	FOR reg, <regs>
		PUSH reg
	ENDM
ENDM

; @ Desc:		Pops all registers that are provided in a delimiter
POPM MACRO	regs:REQ
; @ Params:		DWORD:	regs	-	delimiter containing registers to be popped
; @ Result:		Values on stack popped into registers
; @ Comments:	Registers must be in the reverse order of PUSHM
	FOR reg, <regs>
		POP reg
	ENDM
ENDM

; @ Desc:		Pops the argument then pushes it back on stack
POPUSH MACRO rm
; @ Params:		WORD | DWORD:	rm	-	register or memory location
; @ Result:		r/m popped and then pushed back on stack
	POP rm
	PUSH rm
ENDM

; @ Desc:		Rounds up to align a value on a DWORD boundary for the stack
stackAlign MACRO val
; @ Params:		DWORD:	val		-	a value
; @ Result:		DWORD:	eax		-	val rounded up to nearest multiple of 4
; @ Comments:	If parameter is eax register, it is mutated to new val
	LOCAL done
	IF TYPE val EQ TYPE DWORD
		MOV eax, val
	ELSE
		MOVZX eax, val
	ENDIF
		TEST al, 3h		; If already aligned on DWORD boardary, don't change
		JZ done			;
		AND al, 0FCh	; Clear bits 1 and 0
		ADD eax, 4		; Add 4
done:
ENDM

; @ Desc:		Scans a string for a specific character
strScan MACRO	src, c
; @ Params:		DWORD:	src		-	offset of the string; must be a register or memory location
;				DWORD:	c		-	character to be found
; @ Result:		DWORD:	src		-	offset of char + 1
; @ Comments:	Assumes that string contains the character. Will not stop until character is found
	PUSHM < edi, ecx, eax >
	PUSH src
	POP edi
	PUSH c
	POP eax
	MOV ecx, -1
	REPNE SCASB
	MOV src, edi
	POPM < eax, ecx, edi >
ENDM