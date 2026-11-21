INCLUDE Config.inc
INCLUDE Chess.inc

PUBLIC InitHeap

HeapCreate PROTO,	flOptions:DWORD,
					dwInitialSize:DWORD,
					dwMaximumSize:DWORD

.code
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