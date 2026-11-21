INCLUDE Config.inc
INCLUDE Chess.inc

PUBLIC InitHeap
PUBLIC AllocHeap
PUBLIC DeallocHeap

; Source: https://learn.microsoft.com/en-us/windows/win32/api/heapapi/nf-heapapi-heapalloc
HeapAlloc PROTO,		hHeap:DWORD,
						dwFlags:DWORD,
						dwBytes:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/heapapi/nf-heapapi-heapfree
HeapFree PROTO,			hHeap:DWORD,
						dwFlags:DWORD,
						lpMem:DWORD

HeapCreate PROTO,	flOptions:DWORD,
					dwInitialSize:DWORD,
					dwMaximumSize:DWORD

.code
; @ Desc:		Allocates space on a heap
AllocHeap PROC

AllocHeap ENDP

; @Desc:		Deallocates space on a heap
DeallocHeap PROC

DeallocHeap ENDP

; @ Desc:		Creates a new heap object
InitHeap PROC
; @ Params:		DWORD:	eax		-	Initial size of heap
; @ Return:		DWORD:	eax		-	hHeap handle to the new heap object
	INVOKE HeapCreate,	NULL,	; flOptions
						eax,	; dwinitialSize
						NULL	; dwMaximumSize
	RET
InitHeap ENDP

END