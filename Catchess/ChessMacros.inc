; @ Description: Copies data from one struct to another of the same type
copyStruct MACRO structSize, hSrc, hDest
; @ Params:		structSize	-		Size of the struct
;				hSrc		-		Address of source struct
;				hDest		-		Address of destination struct
	PUSH edi
	PUSH esi
	PUSH ecx

	MOV ecx, structSize
	MOV esi, hSrc
	MOV edi, hDest
	REP MOVSB

	POP ecx
	POP esi
	POP edi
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

; @ Description: Allocates memory on the heap for a string
strCreate MACRO str, bufSize, hHeap
; @ Params:		BYTE:	str		-	String (array of byte characters)
;				DWORD:	bufSize	-	Size of buffer for string
;				DWORD:	hHeap	-	Handle to the heap to be used
; @ Result:		DWORD:	eax		-	Pointer to the offset of the string
; @ Comments:	Allocates a memory block of bufSize + 1 to include the null terminator of the string

ENDM