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

; @ Description: Allocates memory on the heap for a string
strCreate MACRO str, bufSize, hHeap
; @ Params:		BYTE:	str		-	String (array of byte characters)
;				DWORD:	bufSize	-	Size of buffer for string
;				DWORD:	hHeap	-	Handle to the heap to be used
; @ Result:		DWORD:	eax		-	Pointer to the offset of the string
; @ Comments:	Allocates a memory block of bufSize + 1 to include the null terminator of the string

ENDM